variable "project_id" {
  description = "GCP project ID. The workflow passes GCP_PROJECT_ID."
  type        = string
}

variable "region" {
  type    = string
  default = "us-east1"
}

variable "zone" {
  type    = string
  default = "us-east1-b"
}

variable "project_name" {
  type    = string
  default = "multicloud"
}

variable "cost_center" {
  description = "Value for the cost_center label on every resource. Lowercase letters, numbers, - and _ only."
  type        = string
  default     = "engineering"

  validation {
    condition     = can(regex("^[a-z0-9_-]{1,63}$", var.cost_center))
    error_message = "cost_center must be 1-63 lowercase letters, numbers, - or _."
  }
}

# ---------------------------------------------------------------------------
# Size and protection
#
# Defaults are TEST SIZE, built for daily create and destroy:
#   1 GKE node, small VM, small single-zone database, protections off.
#
# For real production, change to:
#   vm_machine_type     = "e2-standard-2"
#   gke_machine_type    = "e2-standard-4"
#   gke_node_zones      = []        (all 3 zones)
#   gke_nodes_per_zone  = 2
#   sql_tier            = "db-custom-2-7680"
#   sql_high_availability = true
#   deletion_protection = true
# ---------------------------------------------------------------------------

variable "vm_machine_type" {
  type    = string
  default = "e2-small"
}

variable "gke_machine_type" {
  type    = string
  default = "e2-standard-2"
}

variable "gke_node_zones" {
  description = "Zones for GKE nodes. Empty list means all zones in the region."
  type        = list(string)
  default     = ["us-east1-b"]
}

variable "gke_nodes_per_zone" {
  type    = number
  default = 1
}

variable "sql_tier" {
  type    = string
  default = "db-f1-micro"
}

variable "sql_high_availability" {
  type    = bool
  default = false
}

variable "deletion_protection" {
  description = "Block destroy of GKE and Cloud SQL. Keep false for daily create and destroy."
  type        = bool
  default     = false
}
