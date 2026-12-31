variable "name" {
  type = string
}

variable "username" {
  type    = string
  default = "appadmin"
}

variable "labels" {
  type    = map(string)
  default = {}
}
