variable "name" { type = string }
variable "cidr_block" { type = string }
variable "public_subnets" {
  type        = map(string)
  description = "Map of availability zone to public subnet CIDR."
  validation {
    condition     = length(var.public_subnets) >= 2
    error_message = "At least two public subnets are required."
  }
}
variable "private_subnets" {
  type        = map(string)
  description = "Map of availability zone to private subnet CIDR."
  validation {
    condition     = length(var.private_subnets) >= 2
    error_message = "At least two private subnets are required."
  }
}
variable "enable_nat_gateway" {
  type        = bool
  description = "Create one NAT gateway for outbound private-subnet access."
  default     = true
}
variable "tags" {
  type    = map(string)
  default = {}
}
