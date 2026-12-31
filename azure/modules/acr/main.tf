# ACR names are global across all of Azure. A random suffix avoids clashes
# with other customers and with a just-deleted registry on daily recreate.
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

resource "azurerm_container_registry" "this" {
  name                          = "${substr(replace(var.name, "-", ""), 0, 44)}${random_string.suffix.result}"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  sku                           = var.sku
  admin_enabled                 = false
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = var.tags
}
