resource "random_password" "database" {
  length           = 24
  special          = true
  override_special = "!#$%&*+-=?@^_"
}

resource "google_secret_manager_secret" "database" {
  secret_id = "${var.name}-database"
  replication {
    auto {}
  }
  labels = var.labels
}

resource "google_secret_manager_secret_version" "database" {
  secret      = google_secret_manager_secret.database.id
  secret_data = jsonencode({ username = var.username, password = random_password.database.result })
}
