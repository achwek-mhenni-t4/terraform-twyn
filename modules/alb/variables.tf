variable "region" {
  type    = string
  default = "eu-west-1"
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "service_port" {
  type    = number
  default = 8080
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "tier" {
  type    = string
  default = "tier1"
}

variable "lb-name"{
  type    = string
  default = "dev-internal-twyn-orchestrator"
}

variable "allowed_cidrs" {
  type = list(string)}

variable "tags" {
  type = map(string)
  default = {}
}

variable "vpc_cidr" {
  type = string
}