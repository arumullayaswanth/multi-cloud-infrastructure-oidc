resource "azuread_application_registration" "github_terraform" {
  display_name     = var.application_display_name
  sign_in_audience = "AzureADMyOrg"
}

resource "azuread_service_principal" "github_terraform" {
  client_id                    = azuread_application_registration.github_terraform.client_id
  app_role_assignment_required = false
  description                  = "GitHub Actions Terraform deployment identity"
}
