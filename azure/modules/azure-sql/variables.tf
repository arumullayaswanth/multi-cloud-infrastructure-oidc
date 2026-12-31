variable "name" { type = string }
variable "location" {
  description = "Region of the network and the private endpoint."
  type        = string
}
variable "server_location" {
  description = "Region of the SQL server. Null means the same as location."
  type        = string
  default     = null
}
variable "resource_group_name" { type = string }
variable "subnet_id" { type = string }
variable "administrator_login" { type = string }
variable "administrator_password" {
  type      = string
  sensitive = true
}
variable "database_name" {
  type    = string
  default = "app"
}
variable "sku_name" {
  type    = string
  default = "Basic"
}
variable "zone_redundant" {
  type    = bool
  default = false
}
variable "tags" {
  type    = map(string)
  default = {}
}
