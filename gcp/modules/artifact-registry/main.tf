resource "google_artifact_registry_repository" "this" {
  location               = var.location
  repository_id          = var.name
  description            = "Docker images managed by Terraform"
  format                 = "DOCKER"
  labels                 = var.labels
  cleanup_policy_dry_run = false
  cleanup_policies {
    id     = "keep-recent"
    action = "KEEP"
    most_recent_versions { keep_count = var.images_to_keep }
  }
}
