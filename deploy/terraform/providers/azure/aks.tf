resource "azurerm_kubernetes_cluster" "sifnode" {
  name                = var.cluster_name
  location            = azurerm_resource_group.sifnode.location
  resource_group_name = azurerm_resource_group.sifnode.name
  dns_prefix          = var.cluster_name
  kubernetes_version  = var.kubernetes_version

  default_node_pool {
    name           = "default"
    node_count     = var.node_count
    vm_size        = var.vm_size
    vnet_subnet_id = azurerm_subnet.aks_subnet.id
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "azure"
    load_balancer_sku = "standard"
  }

  tags = var.tags
}
