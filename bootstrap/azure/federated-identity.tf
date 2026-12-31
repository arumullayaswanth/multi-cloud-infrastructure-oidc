resource "azuread_application_federated_identity_credential" "github" {
  for_each = var.github_environments

  application_id = azuread_application_registration.github_terraform.id
  display_name   = replace(each.value, "_", "-")
  description    = "GitHub Actions environment ${each.value}"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${local.repository}:environment:${each.value}"
}
