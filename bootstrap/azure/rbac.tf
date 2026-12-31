resource "azurerm_role_assignment" "deployment_contributor" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.github_terraform.object_id
}

resource "azurerm_role_assignment" "deployment_user_access" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "User Access Administrator"
  principal_id         = azuread_service_principal.github_terraform.object_id
}

resource "azurerm_role_assignment" "state_blob_data" {
  scope                = azurerm_storage_account.terraform_state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azuread_service_principal.github_terraform.object_id
}
