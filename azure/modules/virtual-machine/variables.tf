variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "subnet_id" { type = string }
variable "size" {
  type    = string
  default = "Standard_B2s"
}
variable "admin_username" {
  type    = string
  default = "azureuser"
}
variable "admin_password" {
  type        = string
  description = "Administrator password for the VM."
  sensitive   = true
}
variable "tags" {
  type    = map(string)
  default = {}
}
