resource "random_string" "suffix" {
  length  = 5
  special = false
  upper   = false
}
resource "random_password" "database" {
  length           = 24
  special          = true
  override_special = "!#$%&*+-=?@^_"
}

resource "azurerm_key_vault" "this" {
  name                          = "${substr(var.name, 0, 18)}-${random_string.suffix.result}"
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = var.tenant_id
  sku_name                      = "standard"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = var.purge_protection_enabled
  soft_delete_retention_days    = 7
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = var.tags
}

resource "azurerm_key_vault_secret" "username" {
  name         = "database-username"
  value        = var.username
  key_vault_id = azurerm_key_vault.this.id
  depends_on   = [azurerm_role_assignment.secret_officer]
}

resource "azurerm_key_vault_secret" "password" {
  name         = "database-password"
  value        = random_password.database.result
  key_vault_id = azurerm_key_vault.this.id
  depends_on   = [azurerm_role_assignment.secret_officer]
}

resource "azurerm_role_assignment" "secret_officer" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = var.deployer_object_id
}
