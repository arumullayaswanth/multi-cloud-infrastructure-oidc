variable "name" {
  type = string
}

variable "zone" {
  type = string
}

variable "machine_type" {
  type    = string
  default = "e2-micro"
}

variable "subnetwork_id" {
  type = string
}

variable "labels" {
  type    = map(string)
  default = {}
}
