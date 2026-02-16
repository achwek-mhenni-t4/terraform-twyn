variable "environment" {
  description = "Environment name"
  type        = string
}

variable "tier" {
  description = "Tier name (tier1, tier2, or customer name for tier2)"
  type        = string
}

variable "environment" {}
variable "tier" {}
variable "name" {}

variable "vpc_id" {}
variable "subnets" {}
variable "allowed_sg_ids" { type = list(string) }

variable "engine_version" {}
variable "instance_class" {}

variable "storage" {}
variable "max_storage" {}

variable "master_username" {}
variable "master_password" {}

variable "tags" { type = map(string) }
