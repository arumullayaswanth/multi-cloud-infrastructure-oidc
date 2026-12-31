variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "images_to_keep" {
  type    = number
  default = 20
}

variable "labels" {
  type    = map(string)
  default = {}
}
