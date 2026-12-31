variable "subscription_id" {
  description = "Azure subscription ID used for bootstrap and deployments."
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID."
  type        = string
}

variable "location" {
  type    = string
  default = "eastus"
}

variable "state_resource_group_name" {
  type    = string
  default = "terraform-state-rg"
}

variable "state_storage_account_prefix" {
  description = "Lowercase alphanumeric prefix; a random suffix is appended."
  type        = string
  default     = "mctfstate"

  validation {
    condition     = can(regex("^[a-z0-9]{3,16}$", var.state_storage_account_prefix))
    error_message = "The storage account prefix must contain 3-16 lowercase letters or numbers."
  }
}

variable "state_storage_replication_type" {
  type    = string
  default = "GRS"
}

variable "application_display_name" {
  type    = string
  default = "github-terraform"
}

variable "github_owner" {
  type    = string
  default = "arumullayaswanth"
}

variable "github_repository" {
  type    = string
  default = "multi-cloud-infrastructure-oidc"
}

variable "github_environments" {
  description = "GitHub environments receiving Azure federated credentials."
  type        = set(string)
  default = [
    "azure-production-plan",
    "azure-production-apply"
  ]
}

variable "tags" {
  type = map(string)
  default = {
    ManagedBy = "terraform"
    Project   = "multi-cloud-infrastructure-oidc"
  }
}
