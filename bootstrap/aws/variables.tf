variable "aws_region" {
  description = "AWS region containing the Terraform state bucket."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix used for project IAM resources."
  type        = string
  default     = "multicloud"
}

variable "state_bucket_prefix" {
  description = "Globally unique state bucket prefix; account ID and region are appended."
  type        = string
  default     = "multicloud-terraform-state"
}

variable "deployment_role_name" {
  description = "IAM role assumed by GitHub Actions."
  type        = string
  default     = "github-terraform"
}

variable "create_oidc_provider" {
  description = "Create the GitHub OIDC provider. Set false if the account already has one."
  type        = bool
  default     = true
}

variable "github_owner" {
  description = "GitHub organization or user name, preserving case."
  type        = string
  default     = "arumullayaswanth"
}

variable "github_repository" {
  description = "GitHub repository name."
  type        = string
  default     = "multi-cloud-infrastructure-oidc"
}

variable "github_environments" {
  description = "GitHub environments accepted by this AWS role."
  type        = set(string)
  default = [
    "aws-production-plan",
    "aws-production-apply"
  ]
}

variable "tags" {
  description = "Tags applied to bootstrap resources."
  type        = map(string)
  default = {
    ManagedBy = "terraform"
    Project   = "multi-cloud-infrastructure-oidc"
  }
}
