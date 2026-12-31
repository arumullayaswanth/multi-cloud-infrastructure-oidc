variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "virtual_machine_id" { type = string }
variable "retention_days" {
  type    = number
  default = 30
}
variable "cpu_threshold" {
  type    = number
  default = 80
}
variable "tags" {
  type    = map(string)
  default = {}
}
