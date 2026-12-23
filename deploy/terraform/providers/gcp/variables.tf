variable "project_id" {
  description = "GCP project id. Leave empty to fall back to the project configured in gcloud."
  type        = string
  default     = ""
}

variable "region" {
  description = "GCP region for the regional cluster (e.g. us-central1)"
  type        = string
}

variable "cluster_name" {
  description = "GKE cluster name"
  type        = string
}

variable "network_cidr" {
  description = "Primary range of the cluster subnetwork"
  type        = string
  default     = "10.0.0.0/16"
}

variable "cluster_version" {
  description = "GKE master version. Null selects the current default."
  type        = string
  default     = null
}

variable "labels" {
  description = "Labels applied to the cluster and node pool"
  type        = map(string)
  default     = {}
}

variable "desired_capacity" {
  description = "desired kubes nodes pre cluster (used when max == min)"
  default     = 1
}

variable "max_capacity" {
  description = "Max capacity of nodes per cluster (autoscaling upper bound)"
  default     = 3
}

variable "min_capacity" {
  description = "Min capacity of nodes per cluster (autoscaling lower bound)"
  default     = 1
}

variable "instance_type" {
  description = "GCE machine type for cluster nodes"
  default     = "e2-medium"
}

variable "disk_type" {
  description = "GCE disk type for cluster nodes"
  default     = "pd-standard"
}

variable "disk_size" {
  description = "Node boot disk size in GB"
  default     = 100
}

variable "deletion_protection" {
  description = "Enable GKE deletion protection on the cluster"
  type        = bool
  default     = false
}