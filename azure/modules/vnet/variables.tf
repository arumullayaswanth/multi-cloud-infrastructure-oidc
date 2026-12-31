variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "address_space" {
  type    = string
  default = "10.0.0.0/16"
}
variable "compute_subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}
variable "aks_subnet_cidr" {
  type    = string
  default = "10.0.2.0/23"
}
variable "database_subnet_cidr" {
  type    = string
  default = "10.0.4.0/24"
}
variable "tags" {
  type    = map(string)
  default = {}
}
