variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "subnet_id" { type = string }
variable "acr_id" { type = string }
variable "node_count" {
  type    = number
  default = 1
}
variable "vm_size" {
  type    = string
  default = "Standard_D2s_v5"
}
variable "service_cidr" {
  type    = string
  default = "10.10.0.0/16"
}
variable "dns_service_ip" {
  type    = string
  default = "10.10.0.10"
}
variable "tags" {
  type    = map(string)
  default = {}
}
