locals {
  deployment_roles = toset([
    "roles/artifactregistry.admin",
    "roles/compute.instanceAdmin.v1",
    "roles/compute.networkAdmin",
    "roles/compute.securityAdmin",
    "roles/container.admin",
    "roles/iam.serviceAccountAdmin",
    "roles/iam.serviceAccountUser",
    "roles/monitoring.admin",
    "roles/secretmanager.admin",
    "roles/serviceusage.serviceUsageAdmin",
    "roles/cloudsql.admin",
    "roles/storage.admin"
  ])
}

resource "google_project_iam_member" "deployment" {
  for_each = local.deployment_roles
  project  = var.project_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.github_terraform.email}"
}
