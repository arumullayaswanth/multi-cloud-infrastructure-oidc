variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "tenant_id" { type = string }
variable "deployer_object_id" {
  type        = string
  description = "Object ID of the service principal running Terraform."
}
variable "username" {
  type    = string
  default = "appadmin"
}
variable "purge_protection_enabled" {
  type    = bool
  default = false
}
variable "public_network_access_enabled" {
  type    = bool
  default = true
}
variable "tags" {
  type    = map(string)
  default = {}
}
