variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "multicloud"
}

variable "vpc_cidr" {
  type    = string
  default = "10.1.0.0/16"
}

variable "eks_endpoint_cidrs" {
  description = "Trusted CIDRs for a public Kubernetes API endpoint. Empty means private endpoint only, reachable from inside the VPC."
  type        = list(string)
  default     = []

  validation {
    condition     = !contains(var.eks_endpoint_cidrs, "0.0.0.0/0")
    error_message = "0.0.0.0/0 is not allowed."
  }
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
#   1 small EKS node, small EC2, small single-AZ RDS, protections off.
#
# For real production, change to:
#   ec2_instance_type      = "t3.small"
#   eks_node_instance_type = "m6i.large"
#   eks_desired_nodes      = 2
#   eks_min_nodes          = 2
#   eks_max_nodes          = 6
#   rds_instance_class     = "db.t4g.small"
#   rds_multi_az           = true
#   rds_backup_retention_days = 14
#   deletion_protection    = true
#   secret_recovery_window_days = 30
# ---------------------------------------------------------------------------

variable "ec2_instance_type" {
  type    = string
  default = "t3.micro"
}

variable "eks_node_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "eks_desired_nodes" {
  type    = number
  default = 1
}

variable "eks_min_nodes" {
  type    = number
  default = 1
}

variable "eks_max_nodes" {
  type    = number
  default = 2
}

variable "rds_instance_class" {
  type    = string
  default = "db.t4g.micro"
}

variable "rds_multi_az" {
  type    = bool
  default = false
}

variable "rds_backup_retention_days" {
  type    = number
  default = 1
}

variable "deletion_protection" {
  description = "Protect RDS, S3 and ECR from destroy. Keep false for daily create and destroy."
  type        = bool
  default     = false
}

variable "secret_recovery_window_days" {
  description = "Days a deleted secret can be recovered. 0 deletes immediately, so the next create starts clean."
  type        = number
  default     = 0
}
