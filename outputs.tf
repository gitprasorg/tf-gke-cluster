output "cluster_name" {
  description = "Name of the GKE cluster."
  value       = google_container_cluster.gke.name
}

output "cluster_location" {
  description = "Zonal location of the GKE cluster."
  value       = google_container_cluster.gke.location
}

output "get_credentials_command" {
  description = "Command to configure kubectl credentials for this cluster."
  value       = "gcloud container clusters get-credentials ${google_container_cluster.gke.name} --zone ${var.zone} --project ${var.project_id}"
}
