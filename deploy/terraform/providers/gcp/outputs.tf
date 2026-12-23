output "cluster_name" {
  description = "Name of the GKE cluster"
  value       = google_container_cluster.main.name
}

output "region" {
  description = "Region of the GKE cluster"
  value       = google_container_cluster.main.location
}

output "endpoint" {
  description = "Control plane endpoint"
  value       = "https://${google_container_cluster.main.endpoint}"
}

output "ca_certificate" {
  description = "Cluster CA certificate (base64)"
  value       = google_container_cluster.main.ca_certificate
}

output "kubeconfig_command" {
  description = "Command that fetches a kubeconfig for this cluster into the current directory"
  value       = "gcloud container clusters get-credentials ${google_container_cluster.main.name} --region ${google_container_cluster.main.location} --kubeconfig $(pwd)/kubeconfig_sifchain-${var.cluster_name}"
}