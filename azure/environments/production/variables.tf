variable "location" {
  type    = string
  default = "eastus"
}

variable "project_name" {
  type    = string
  default = "multicloud"
}

variable "tenant_id" {
  description = "Entra tenant ID. The workflow passes AZURE_TENANT_ID."
  type        = string
}

variable "deployer_object_id" {
  description = "Object ID of the identity running Terraform. Gets Key Vault secret access. The workflow passes AZURE_OBJECT_ID."
  type        = string
}

variable "admin_ssh_public_key" {
  description = "OpenSSH public key for the VM. The workflow passes AZURE_VM_SSH_PUBLIC_KEY."
  type        = string
  sensitive   = true
}

variable "cost_center" {
  description = "Value for the CostCenter tag on every resource."
  type        = string
  default     = "engineering"
}

# ---------------------------------------------------------------------------
# Size and protection
#
# Defaults are TEST SIZE, built for daily create and destroy:
#   1 small AKS node, small VM, Basic SQL, LRS storage, protections off.
#
# For real production, change to:
#   vm_size                  = "Standard_D2s_v5"
#   aks_vm_size              = "Standard_D4s_v5"
#   aks_node_count           = 2
#   sql_sku_name             = "S0"
#   storage_replication_type = "GRS"
#   acr_sku                  = "Standard"
#   log_retention_days       = 90
#   key_vault_purge_protection = true
# ---------------------------------------------------------------------------

# This subscription can't use B-series or Dsv5 in eastus.
# Allowed 2-vCPU sizes there: Standard_D2s_v4, Standard_D2as_v4, Standard_D2s_v7.
variable "vm_size" {
  type    = string
  default = "Standard_D2s_v4"
}

variable "aks_vm_size" {
  type    = string
  default = "Standard_D2s_v4"
}

# This subscription can't create SQL servers in eastus. centralus and westus3
# are allowed. The private endpoint stays in the eastus network.
variable "sql_location" {
  description = "Region of the SQL server. Null means the same as location."
  type        = string
  default     = "centralus"
}

variable "aks_node_count" {
  type    = number
  default = 1
}

variable "sql_sku_name" {
  type    = string
  default = "Basic"
}

variable "storage_replication_type" {
  type    = string
  default = "LRS"
}

variable "acr_sku" {
  type    = string
  default = "Basic"
}

variable "log_retention_days" {
  type    = number
  default = 30
}

variable "key_vault_purge_protection" {
  description = "When true, a deleted Key Vault and its name are locked for the retention period. Keep false for daily create and destroy."
  type        = bool
  default     = false
}
