variable "location" {
  description = "Azure region"
  type        = string
  default     = "westeurope"
}

variable "resource_group" {
  description = "Azure resource group name"
  type        = string
}

variable "cluster_version" {
  description = "AKS cluster version"
  type        = string
  default     = "1.24"
}

variable "cluster_name" {
  description = "AKS cluster name"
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
  default = "Standard_DS2_v2"
}

variable "disk_size" {
  default = 100
}