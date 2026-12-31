resource "random_string" "storage_suffix" {
  length  = 8
  special = false
  upper   = false
}

resource "azurerm_storage_account" "terraform_state" {
  name                            = substr("${var.state_storage_account_prefix}${random_string.storage_suffix.result}", 0, 24)
  resource_group_name             = azurerm_resource_group.state.name
  location                        = azurerm_resource_group.state.location
  account_tier                    = "Standard"
  account_replication_type        = var.state_storage_replication_type
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = true
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 30
    }

    container_delete_retention_policy {
      days = 30
    }
  }

  tags = var.tags
}

# The identity running bootstrap needs data access to create the container,
# because shared keys are disabled.
resource "azurerm_role_assignment" "bootstrap_runner_blob_data" {
  scope                = azurerm_storage_account.terraform_state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}

# Role assignments can take a minute to take effect.
resource "time_sleep" "wait_for_blob_rbac" {
  create_duration = "90s"
  depends_on = [
    azurerm_role_assignment.bootstrap_runner_blob_data,
    azurerm_role_assignment.state_blob_data,
  ]
}

resource "azurerm_storage_container" "terraform_state" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.terraform_state.id
  container_access_type = "private"
  depends_on            = [time_sleep.wait_for_blob_rbac]
}
