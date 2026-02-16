variable "ecs_ingress_rules" {
  type = list(object({
    description = string
    port        = number
    protocol    = string
    source_sg   = string
  }))
}
