data "google_compute_image" "debian" {
  family  = "debian-12"
  project = "debian-cloud"
}

resource "google_service_account" "this" {
  account_id   = substr(replace("${var.name}-vm", "_", "-"), 0, 30)
  display_name = "${var.name} VM"
}

resource "google_compute_instance" "this" {
  name         = var.name
  machine_type = var.machine_type
  zone         = var.zone
  tags         = ["https-server"]
  boot_disk {
    initialize_params {
      image = data.google_compute_image.debian.self_link
      size  = 20
      type  = "pd-balanced"
    }
  }
  network_interface {
    subnetwork = var.subnetwork_id
  }
  service_account {
    email  = google_service_account.this.email
    scopes = ["cloud-platform"]
  }
  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }
  labels = var.labels

  # The console SSH button and gcloud add short-lived keys to metadata.
  # Ignore them so Terraform doesn't remove them on every plan.
  lifecycle {
    ignore_changes = [metadata["ssh-keys"]]
  }
}
