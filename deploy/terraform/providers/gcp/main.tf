//
// Sifchain GKE provider module.
//
// Mirrors the interface of ../aws: a VPC-equivalent network is provisioned,
// a regional GKE cluster with an autoscaling node pool is created on top of
// it, and a kubernetes provider is wired up from the cluster endpoint so
// that helm/kubectl driven tooling (deploy/rake) can talk to the cluster.
//
terraform {
  required_version = ">= 1.3"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.50, < 7.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.24"
    }
  }
}

provider "google" {
  project = var.project_id != "" ? var.project_id : null
  region  = var.region
}

data "google_client_config" "default" {}

//
// Network (VPC equivalent)
//
resource "google_compute_network" "main" {
  name                    = var.cluster_name
  auto_create_subnetworks = false

  description = "Sifchain cluster network (${var.cluster_name})"
}

resource "google_compute_subnetwork" "main" {
  name          = var.cluster_name
  region        = var.region
  network       = google_compute_network.main.id
  ip_cidr_range = var.network_cidr

  description = "Sifchain cluster subnetwork (${var.cluster_name})"
}

//
// GKE cluster
//
resource "google_container_cluster" "main" {
  name     = var.cluster_name
  location = var.region

  network    = google_compute_network.main.id
  subnetwork = google_compute_subnetwork.main.id

  // A managed node pool is declared below; drop the default one.
  remove_default_node_pool = true
  initial_node_count       = 1

  // The default cluster version is used when the variable is null.
  version = var.cluster_version

  deletion_protection = var.deletion_protection

  node_config {
    // Labels replicated onto the node pool so nodes are traceable back to
    // the chainnet, mirroring the Environment label of the AWS setup.
    labels = local.labels
  }

  resource_labels = local.labels
}

resource "google_container_node_pool" "main" {
  name     = "main"
  cluster  = google_container_cluster.main.id
  location = var.region

  // Static node count when min == max, otherwise autoscaling between the
  // configured bounds. Desired capacity seeds the static case.
  dynamic "autoscaling" {
    for_each = var.max_capacity > var.min_capacity ? [1] : []
    content {
      min_node_count = var.min_capacity
      max_node_count = var.max_capacity
      location       = var.region
    }
  }

  node_count = var.max_capacity > var.min_capacity ? null : var.desired_capacity

  node_config {
    machine_type = var.instance_type
    disk_size_gb = var.disk_size
    disk_type    = var.disk_type

    oauth_scopes = [
      "https://www.googleapis.com/auth/devstorage.read_only",
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring",
      "https://www.googleapis.com/auth/servicecontrol",
      "https://www.googleapis.com/auth/service.management.readonly",
      "https://www.googleapis.com/auth/trace.append",
    ]

    labels = local.labels

    // The default compute service account carries the node permissions
    // required by GKE; consider Workload Identity for sifnode workloads
    // that need to call GCP APIs directly.
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  upgrade_settings {
    max_surge       = 1
    max_unavailable = 0
  }
}

//
// Kubernetes provider, wired from the cluster itself (same pattern as the
// AWS module wiring the kubernetes provider off the EKS data sources).
//
data "google_container_cluster" "cluster" {
  name     = google_container_cluster.main.name
  location = google_container_cluster.main.location

  depends_on = [google_container_node_pool.main]
}

provider "kubernetes" {
  host                   = "https://${data.google_container_cluster.cluster.endpoint}"
  cluster_ca_certificate = base64decode(data.google_container_cluster.cluster.ca_certificate)
  token                  = data.google_client_config.default.access_token
  load_config_file       = false
}

locals {
  labels = merge(
    { "terraform" = "true" },
    { "cluster" = var.cluster_name },
    var.labels,
  )
}