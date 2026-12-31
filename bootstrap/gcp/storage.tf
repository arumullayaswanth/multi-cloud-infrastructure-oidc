resource "google_storage_bucket" "terraform_state" {
  project                     = var.project_id
  name                        = "${var.state_bucket_prefix}-${data.google_project.current.number}"
  location                    = var.state_bucket_location
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  # Lets destroy delete the bucket even when it holds state files.
  force_destroy = true

  versioning {
    enabled = true
  }

  labels = var.labels

  depends_on = [google_project_service.required]
}

resource "google_storage_bucket_iam_member" "terraform_state" {
  bucket = google_storage_bucket.terraform_state.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.github_terraform.email}"
}
