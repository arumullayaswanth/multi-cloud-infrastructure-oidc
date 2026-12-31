variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "subnet_id" { type = string }
variable "https_source_prefixes" {
  type        = list(string)
  description = "Address prefixes allowed to reach HTTPS; empty by default."
  default     = []
}
variable "tags" {
  type    = map(string)
  default = {}
}
