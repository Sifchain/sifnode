output "resource_group_name" {
  value = azurerm_resource_group.sifnode.name
}

output "kubernetes_cluster_name" {
  value = azurerm_kubernetes_cluster.sifnode.name
}

output "client_certificate" {
  value     = azurerm_kubernetes_cluster.sifnode.kube_config.0.client_certificate
  sensitive = true
}

output "kube_config" {
  value     = azurerm_kubernetes_cluster.sifnode.kube_config_raw
  sensitive = true
}

output "host" {
  value     = azurerm_kubernetes_cluster.sifnode.kube_config.0.host
  sensitive = true
}
