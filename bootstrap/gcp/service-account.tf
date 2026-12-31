resource "google_service_account" "github_terraform" {
  project      = var.project_id
  account_id   = var.service_account_id
  display_name = "GitHub Terraform"
  description  = "Service account impersonated by GitHub Actions through WIF"

  depends_on = [google_project_service.required]
}

resource "google_service_account_iam_member" "workload_identity_user" {
  service_account_id = google_service_account.github_terraform.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository_id/${var.github_repository_id}"
}
