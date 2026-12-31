variable "name" { type = string }
variable "subnet_ids" { type = list(string) }
variable "security_group_id" { type = string }
variable "kubernetes_version" {
  type    = string
  default = null
}
variable "node_instance_type" {
  type    = string
  default = "t3.medium"
}
variable "desired_nodes" {
  type    = number
  default = 2
}
variable "min_nodes" {
  type    = number
  default = 1
}
variable "max_nodes" {
  type    = number
  default = 3
}
variable "log_retention_days" {
  type    = number
  default = 30
}
variable "endpoint_public_access_cidrs" {
  type        = list(string)
  description = "CIDRs allowed to reach the public Kubernetes API endpoint. Empty list turns the public endpoint off."
  default     = []
}
variable "tags" {
  type    = map(string)
  default = {}
}
