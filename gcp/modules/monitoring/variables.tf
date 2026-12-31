variable "name" {
  type = string
}

variable "cpu_threshold" {
  type    = number
  default = 0.8
}

variable "labels" {
  type    = map(string)
  default = {}
}
