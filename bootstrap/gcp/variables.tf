variable "project_id" {
  description = "GCP project ID that will contain bootstrap and application resources."
  type        = string
}

variable "region" {
  description = "Default GCP provider region."
  type        = string
  default     = "us-east1"
}

variable "state_bucket_location" {
  description = "Location for the Terraform state bucket."
  type        = string
  default     = "us-east1"
}

variable "state_bucket_prefix" {
  description = "State bucket prefix; the numeric project number is appended."
  type        = string
  default     = "multicloud-terraform-state"
}

variable "workload_identity_pool_id" {
  type    = string
  default = "github-pool"
}

variable "workload_identity_provider_id" {
  type    = string
  default = "github-provider"
}

variable "service_account_id" {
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

variable "github_owner_id" {
  description = "Immutable numeric GitHub owner ID."
  type        = string
}

variable "github_repository_id" {
  description = "Immutable numeric GitHub repository ID."
  type        = string
}

variable "labels" {
  type = map(string)
  default = {
    managed_by = "terraform"
    project    = "multi-cloud-infrastructure-oidc"
  }
}
