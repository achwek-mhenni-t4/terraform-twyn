variable "environment" {}
variable "tags" {
  type = map(string)
}

variable "alb_arn" {}
variable "alb_dns_name" {}

variable "cognito_user_pool_arns" {
  type = list(string)
}

variable "cloudwatch_log_group_arn" {}

variable "burst_limit" {
  default = 100
}

variable "rate_limit" {
  default = 50
}
