variable "environment" {
  description = "Environment name (dev or prod)"
  type        = string
}

variable "table_name" {
  description = "Base name of DynamoDB table"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

