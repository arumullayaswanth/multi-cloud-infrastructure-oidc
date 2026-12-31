variable "name" { type = string }
variable "images_to_keep" {
  type    = number
  default = 20
}
variable "force_delete" {
  description = "Delete the repository even when it holds images."
  type        = bool
  default     = false
}
variable "tags" {
  type    = map(string)
  default = {}
}
