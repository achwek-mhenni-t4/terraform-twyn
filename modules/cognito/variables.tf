variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
}

variable "resource_server_identifier" {
  description = "Identifier for the resource server"
  type        = string
  default     = "twyn-api"
}

variable "customers" {
  description = "Map of customers to create clients for"
  type = map(object({
    name = string
  }))
}
variable "default_scope_name" {
  description = "Default scope name for API access"
  type        = string
}


variable "user_pool_name" {
  type        = string
}

variable "tags" {
  type        = map(string)
  default     = {}
}

variable "client_name" {
      type = string

}


variable "user_pool_id" {
  type = string
}

variable "scopes" {
  type = list(string)
}

variable "token_ttl_minutes" {
  type    = number
  default = 60
}





























*