variable "name" {
  type = string
}

variable "network_name" {
  type = string
}

variable "internal_cidr" {
  type = string
}

variable "https_source_ranges" {
  type        = list(string)
  description = "CIDRs allowed to reach HTTPS; empty by default."
  default     = []
}
