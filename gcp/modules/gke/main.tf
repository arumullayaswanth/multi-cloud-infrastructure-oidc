resource "google_container_cluster" "this" {
  name                     = var.name
  location                 = var.region
  network                  = var.network_id
  subnetwork               = var.subnetwork_id
  remove_default_node_pool = true
  initial_node_count       = 1
  deletion_protection      = var.deletion_protection
  networking_mode          = "VPC_NATIVE"
  # Empty list = all zones in the region (GKE default).
  node_locations = length(var.node_zones) > 0 ? var.node_zones : null
  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }
  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = var.master_cidr
  }
  release_channel {
    channel = "REGULAR"
  }
  resource_labels = var.labels
}

resource "google_container_node_pool" "this" {
  name           = "default"
  location       = var.region
  cluster        = google_container_cluster.this.name
  node_locations = length(var.node_zones) > 0 ? var.node_zones : null
  # node_count is per zone.
  node_count = var.node_count
  node_config {
    machine_type = var.machine_type
    disk_type    = "pd-balanced"
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
    labels       = var.labels

    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }
}
