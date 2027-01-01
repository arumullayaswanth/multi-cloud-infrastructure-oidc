locals {
  environment = "production"
  name        = "${var.project_name}-${local.environment}"
  tags = {
    Project     = var.project_name
    Environment = local.environment
    Env         = "prod"
    CostCenter  = var.cost_center
    ManagedBy   = "terraform"
  }
}
resource "azurerm_resource_group" "this" {
  name     = "${local.name}-rg"
  location = var.location
  tags     = local.tags
}
module "vnet" {
  source               = "../../modules/vnet"
  name                 = "${local.name}-vnet"
  location             = var.location
  resource_group_name  = azurerm_resource_group.this.name
  address_space        = "10.1.0.0/16"
  compute_subnet_cidr  = "10.1.1.0/24"
  aks_subnet_cidr      = "10.1.2.0/23"
  database_subnet_cidr = "10.1.4.0/24"
  tags                 = local.tags
}
module "nsg" {
  source              = "../../modules/nsg"
  name                = "${local.name}-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_id           = module.vnet.compute_subnet_id
  tags                = local.tags
}
data "azurerm_client_config" "current" {}
module "key_vault" {
  source                   = "../../modules/key-vault"
  name                     = "${local.name}-kv"
  location                 = var.location
  resource_group_name      = azurerm_resource_group.this.name
  tenant_id                = var.tenant_id
  deployer_object_id       = data.azurerm_client_config.current.object_id
  purge_protection_enabled = var.key_vault_purge_protection
  tags                     = local.tags
}
module "storage" {
  source              = "../../modules/blob-storage"
  name                = "${local.name}store"
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  replication_type    = var.storage_replication_type
  tags                = local.tags
}
module "acr" {
  source              = "../../modules/acr"
  name                = "${local.name}acr"
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = var.acr_sku
  tags                = local.tags
}
module "vm" {
  source              = "../../modules/virtual-machine"
  name                = "${local.name}-vm"
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_id           = module.vnet.compute_subnet_id
  size                = var.vm_size
  admin_password      = var.admin_password
  tags                = local.tags
}
module "aks" {
  source              = "../../modules/aks"
  name                = "${local.name}-aks"
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_id           = module.vnet.aks_subnet_id
  acr_id              = module.acr.registry_id
  node_count          = var.aks_node_count
  vm_size             = var.aks_vm_size
  tags                = local.tags
}
module "sql" {
  source                 = "../../modules/azure-sql"
  name                   = "${local.name}-sql"
  location               = var.location
  resource_group_name    = azurerm_resource_group.this.name
  subnet_id              = module.vnet.database_subnet_id
  administrator_login    = module.key_vault.username
  administrator_password = module.key_vault.password
  server_location        = var.sql_location
  sku_name               = var.sql_sku_name
  tags                   = local.tags
}
module "monitoring" {
  source              = "../../modules/monitoring"
  name                = local.name
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  virtual_machine_id  = module.vm.virtual_machine_id
  retention_days      = var.log_retention_days
  tags                = local.tags
}
