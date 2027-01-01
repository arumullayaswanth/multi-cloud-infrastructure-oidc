output "azure_client_id" {
  description = "Set as AZURE_CLIENT_ID in Azure GitHub environments."
  value       = azuread_application_registration.github_terraform.client_id
}

output "azure_tenant_id" {
  description = "Set as AZURE_TENANT_ID in Azure GitHub environments."
  value       = var.tenant_id
}

output "azure_subscription_id" {
  description = "Set as AZURE_SUBSCRIPTION_ID in Azure GitHub environments."
  value       = var.subscription_id
}

output "azure_object_id" {
  description = "Set as AZURE_OBJECT_ID in Azure GitHub environments."
  value       = azuread_service_principal.github_terraform.object_id
}

output "state_resource_group_name" {
  description = "Set as AZURE_TF_STATE_RESOURCE_GROUP in the Azure GitHub environments."
  value       = azurerm_resource_group.state.name
}

output "state_storage_account_name" {
  description = "Set as AZURE_TF_STATE_STORAGE_ACCOUNT in the Azure GitHub environments."
  value       = azurerm_storage_account.terraform_state.name
}
