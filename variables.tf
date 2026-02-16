variable "aws_region" {
  type    = string
  default = "sa-east-1"
}

variable "env" {
  type    = string
  default = "dev"
}

variable "vpc_id" {
  type = string
}

variable "face_engine_ami" {
    type    = string

}
variable "score_service_ami" {
  type    = string
}
variable "user_pool_name" {

}
variable "client_name" {
    
}

variable "db_username" {
    type = string
}

variable "db_password" {
    type = string
}