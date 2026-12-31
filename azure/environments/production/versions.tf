terraform {
  required_version = ">= 1.9.0, < 2.0.0"
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 5.16" }
    random  = { source = "hashicorp/random", version = "~> 3.9" }
  }
  backend "azurerm" {}
}
provider "azurerm" {
  features {
    # Azure keeps a deleted Key Vault for 7 days. Purging on destroy lets the
    # next daily create start clean. Only works when purge protection is off.
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = false
    }
    # Destroy deletes the resource group even if Azure added resources to it.
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}
