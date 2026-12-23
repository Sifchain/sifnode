variable "project" {
  description = "GCP project id"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

variable "network" {
  description = "VPC network name"
  type        = string
  default     = "default"
}

variable "subnetwork" {
  description = "VPC subnetwork name"
  type        = string
  default     = "default"
}

variable "cluster_version" {
  description = "GKE cluster version"
  type        = string
  default     = "1.24"
}

variable "cluster_name" {
  description = "GKE cluster name"
  type        = string
}

variable "desired_capacity" {
  description = "desired kubes nodes pre cluster"
  default     = 1
}

variable "max_capacity" {
  description = "Max kubes nodes pre cluster"
  default     = 3
}

variable "min_capacity" {
  description = "Min capacity of nodes pre kubes cluster"
  default     = 1
}

variable "instance_type" {
  default = "e2-medium"
}

variable "disk_size" {
  default = 100
}