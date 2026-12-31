output "resource_group_name" { value = azurerm_resource_group.this.name }
output "vnet_id" { value = module.vnet.vnet_id }
output "vm_private_ip" { value = module.vm.private_ip_address }
output "aks_cluster_name" { value = module.aks.cluster_name }
output "storage_account_name" { value = module.storage.storage_account_name }
output "sql_server_fqdn" { value = module.sql.fully_qualified_domain_name }
output "acr_login_server" { value = module.acr.login_server }
output "key_vault_id" { value = module.key_vault.key_vault_id }
