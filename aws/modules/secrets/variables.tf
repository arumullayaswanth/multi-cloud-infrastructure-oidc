variable "name" { type = string }
variable "username" {
  type    = string
  default = "appadmin"
}
variable "recovery_window_in_days" {
  type    = number
  default = 7
}
variable "tags" {
  type    = map(string)
  default = {}
}
