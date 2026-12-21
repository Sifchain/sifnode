resource "azurerm_virtual_network" "sifnode_vnet" {
  name                = "${var.cluster_name}-vnet"
  location            = azurerm_resource_group.sifnode.location
  resource_group_name = azurerm_resource_group.sifnode.name
  address_space       = ["10.0.0.0/8"]
}

resource "azurerm_subnet" "aks_subnet" {
  name                 = "aks-subnet"
  resource_group_name  = azurerm_resource_group.sifnode.name
  virtual_network_name = azurerm_virtual_network.sifnode_vnet.name
  address_prefixes     = ["10.240.0.0/16"]
}
