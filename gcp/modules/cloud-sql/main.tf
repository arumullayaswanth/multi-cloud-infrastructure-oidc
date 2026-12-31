resource "google_compute_global_address" "private_ip" {
  name          = "${var.name}-sql-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = var.network_id
}

resource "google_service_networking_connection" "private_vpc" {
  network                 = var.network_id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip.name]
  # Removing the peering often fails right after the database is deleted.
  # ABANDON lets destroy finish; the peering goes away with the VPC.
  deletion_policy = "ABANDON"
}

# A deleted Cloud SQL name can't be reused for up to a week, so each
# create gets a new suffix. This makes daily destroy and recreate work.
resource "random_id" "instance_suffix" {
  byte_length = 3
}

resource "google_sql_database_instance" "this" {
  name                = "${var.name}-${random_id.instance_suffix.hex}"
  region              = var.region
  database_version    = var.database_version
  deletion_protection = var.deletion_protection
  settings {
    # PostgreSQL 16 defaults to ENTERPRISE_PLUS, which rejects shared-core tiers
    # such as db-f1-micro. ENTERPRISE supports both small and custom tiers.
    edition           = var.edition
    tier              = var.tier
    availability_type = var.high_availability ? "REGIONAL" : "ZONAL"
    disk_autoresize   = true
    disk_type         = "PD_SSD"
    user_labels       = var.labels
    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true
    }
    ip_configuration {
      ipv4_enabled                                  = false
      private_network                               = var.network_id
      enable_private_path_for_google_cloud_services = true
    }
  }
  depends_on = [google_service_networking_connection.private_vpc]
}

resource "google_sql_database" "this" {
  name     = var.database_name
  instance = google_sql_database_instance.this.name
}

resource "google_sql_user" "this" {
  name     = var.username
  instance = google_sql_database_instance.this.name
  password = var.password
  # The user is removed together with the instance; skip the separate delete.
  deletion_policy = "ABANDON"
}
