output "key_vault_id" { value = azurerm_key_vault.this.id }
output "username" { value = var.username }
output "password" {
  value     = random_password.database.result
  sensitive = true
}
output "password_secret_id" { value = azurerm_key_vault_secret.password.id }
