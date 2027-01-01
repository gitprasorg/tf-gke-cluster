resource "google_compute_network" "gke" {
  count = var.create_network ? 1 : 0

  name                    = var.network_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "gke" {
  count = var.create_network ? 1 : 0

  name          = var.subnet_name
  region        = var.region
  ip_cidr_range = var.subnet_cidr
  network       = google_compute_network.gke[0].id
  stack_type    = "IPV4_ONLY"

  secondary_ip_range {
    range_name    = var.pods_secondary_range_name
    ip_cidr_range = var.pods_cidr
  }

  secondary_ip_range {
    range_name    = var.services_secondary_range_name
    ip_cidr_range = var.services_cidr
  }
}

data "google_compute_network" "existing" {
  count = var.create_network ? 0 : 1

  name = var.network_name
}

data "google_compute_subnetwork" "existing" {
  count = var.create_network ? 0 : 1

  name   = var.subnet_name
  region = var.region
}

locals {
  network_self_link = var.create_network ? google_compute_network.gke[0].self_link : data.google_compute_network.existing[0].self_link
  subnet_self_link  = var.create_network ? google_compute_subnetwork.gke[0].self_link : data.google_compute_subnetwork.existing[0].self_link
  existing_range_names = var.create_network ? [] : [
    for range in data.google_compute_subnetwork.existing[0].secondary_ip_range : range.range_name
  ]
}

resource "google_container_cluster" "gke" {
  name                = var.cluster_name
  project             = var.project_id
  location            = var.zone
  network             = local.network_self_link
  subnetwork          = local.subnet_self_link
  deletion_protection = false

  # Keep the default pool and its node configuration inline to avoid a
  # temporary pool and the extra quota it would consume during replacement.
  # remove_default_node_pool = false
  initial_node_count       = 3

  node_config {
    machine_type = "e2-medium"
    disk_size_gb = 16
    disk_type    = "pd-standard"
  }

  ip_allocation_policy {
    stack_type                    = "IPV4"
    cluster_secondary_range_name  = var.pods_secondary_range_name
    services_secondary_range_name = var.services_secondary_range_name
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  lifecycle {
    precondition {
      condition = var.pods_secondary_range_name != var.services_secondary_range_name && (
        var.create_network || (
          contains(local.existing_range_names, var.pods_secondary_range_name) &&
          contains(local.existing_range_names, var.services_secondary_range_name)
        )
      )
      error_message = "Pods and Services secondary range names must differ, and an existing subnet must contain both configured ranges."
    }
  }
}
