variable "name" { type = string }
variable "vpc_id" { type = string }
variable "https_ingress_cidrs" {
  type        = set(string)
  description = "CIDRs allowed to reach HTTPS; empty by default."
  default     = []
}
variable "tags" {
  type    = map(string)
  default = {}
}
