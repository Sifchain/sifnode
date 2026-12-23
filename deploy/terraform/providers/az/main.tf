terraform {
  required_version = ">= 0.13"
}

provider "azurerm" {
  features {}
}

provider "kubernetes" {
  host                   = element(concat(azurerm_kubernetes_cluster.aks.kube_config, list("")), 0)[0].host
  cluster_ca_certificate = base64decode(element(concat(azurerm_kubernetes_cluster.aks.kube_config, list("")), 0)[0].cluster_ca_certificate)
  client_certificate     = base64decode(element(concat(azurerm_kubernetes_cluster.aks.kube_config, list("")), 0)[0].client_certificate)
  client_key             = base64decode(element(concat(azurerm_kubernetes_cluster.aks.kube_config, list("")), 0)[0].client_key)
  load_config_file       = false
  version                = "~> 1.9"
}

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group
  location = var.location
}

resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.cluster_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = var.cluster_name

  default_node_pool {
    name                = "default"
    node_count          = var.desired_capacity
    vm_size             = var.instance_type
    os_disk_size_gb     = var.disk_size
    min_count           = var.min_capacity
    max_count           = var.max_capacity
    enable_auto_scaling = true
  }

  identity {
    type = "SystemAssigned"
  }

  kubernetes_version = var.cluster_version
}