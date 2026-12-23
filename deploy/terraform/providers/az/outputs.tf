output "kubectl_config" {
  description = "kubectl config"
  value       = azurerm_kubernetes_cluster.aks.kube_config_raw
}