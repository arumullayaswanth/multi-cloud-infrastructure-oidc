output "gcp_project_id" {
  description = "Set as GCP_PROJECT_ID in GCP GitHub environments."
  value       = var.project_id
}

output "gcp_project_number" {
  description = "Set as GCP_PROJECT_NUMBER when needed."
  value       = data.google_project.current.number
}

output "gcp_wif_provider" {
  description = "Set as GCP_WIF_PROVIDER in GCP GitHub environments."
  value       = google_iam_workload_identity_pool_provider.github.name
}

output "gcp_service_account" {
  description = "Set as GCP_SERVICE_ACCOUNT in GCP GitHub environments."
  value       = google_service_account.github_terraform.email
}

output "state_bucket_name" {
  description = "Set as GCP_TF_STATE_BUCKET in the GCP GitHub environments."
  value       = google_storage_bucket.terraform_state.name
}
