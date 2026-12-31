resource "google_compute_firewall" "internal" {
  name          = "${var.name}-internal"
  network       = var.network_name
  direction     = "INGRESS"
  source_ranges = [var.internal_cidr]
  allow {
    protocol = "tcp"
  }
  allow {
    protocol = "udp"
  }
  allow {
    protocol = "icmp"
  }
}

# SSH only through Google's Identity-Aware Proxy. 35.235.240.0/20 is Google's
# fixed IAP range, so the VM needs no public IP and no open port to the internet.
resource "google_compute_firewall" "iap_ssh" {
  name          = "${var.name}-iap-ssh"
  network       = var.network_name
  direction     = "INGRESS"
  source_ranges = ["35.235.240.0/20"]
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_firewall" "https" {
  count         = length(var.https_source_ranges) > 0 ? 1 : 0
  name          = "${var.name}-https"
  network       = var.network_name
  source_ranges = var.https_source_ranges
  target_tags   = ["https-server"]
  allow {
    protocol = "tcp"
    ports    = ["443"]
  }
}
