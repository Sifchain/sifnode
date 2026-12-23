terraform {
  required_version = ">= 0.13"
}

provider "google" {
  project = var.project
  region  = var.region
}

provider "kubernetes" {
  host                   = element(concat(module.gke.endpoint, list("")), 0)
  cluster_ca_certificate = base64decode(element(concat(module.gke.ca_certificate, list("")), 0))
  token                  = data.google_client_config.current.access_token
  load_config_file       = false
  version                = "~> 1.9"
}

data "google_client_config" "current" {}

module "gke" {
  source     = "terraform-google-modules/kubernetes-engine/google"
  version    = "~> 24.0"
  project_id = var.project
  name       = var.cluster_name
  region     = var.region

  network              = var.network
  subnetwork           = var.subnetwork
  initial_node_count   = var.desired_capacity
  node_count           = var.desired_capacity
  min_master_version   = var.cluster_version
  release_channel      = "REGULAR"
  remove_default_node_pool = true

  node_pools = [{
    name               = "default-node-pool"
    machine_type       = var.instance_type
    disk_size_gb       = var.disk_size
    disk_type          = "pd-standard"
    auto_repair         = true
    auto_upgrade        = true
    initial_node_count  = var.desired_capacity
    min_count          = var.min_capacity
    max_count          = var.max_capacity
  }]

  network_policy = false
  regional       = true
}