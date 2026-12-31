output "vnet_id" { value = azurerm_virtual_network.this.id }
output "compute_subnet_id" { value = azurerm_subnet.compute.id }
output "aks_subnet_id" { value = azurerm_subnet.aks.id }
output "database_subnet_id" { value = azurerm_subnet.database.id }
