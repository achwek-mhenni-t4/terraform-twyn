module "network" {
  source = "./modules/network"
  vpc_id = var.vpc_id
}


module "cognito" {
  source            = "./modules/cognito"
  environment       = var.environment
  tier1_customers   = var.tier1_customers
  tier2_customers   = var.tier2_customers
}


module "dynamodb" {
  source = "./modules/dynamo"

  environment = "dev"
  table_name  = "twyn-customers"
  tags        = var.tags
}


module "secrets" {
  source = "./modules/secrets"
  db_username = var.db_username
  db_password = var.db_password
}

module "alb" {
  source = "./modules/alb"

  lb-name            = var.lb-name
  environment        = var.environment
  vpc_id             = var.vpc_id
  private_subnet_ids = var.private_subnet_ids
  vpc_cidr           = var.vpc_cidr
  tags               = var.tags
}


/* module "ecs" {
  source = "./modules/ecs"

}
   */
/*    
module "ec2_services" {
  source = "./modules/ec2"

  face_engine_ami   = var.face_engine_ami
  score_service_ami = var.score_service_ami

  subnet = module.network.subnet_ids[0]
  security_groups = [module.security_groups.ec2_sg]
} */

/* module "tier1_db" {
  source = "./modules/rds"

  tier        = "tier1"
  environment = "prod"

  storage = 100
}
module "customer1_db" {
  source = "./modules/rds"

  tier          = "tier2"
  environment   = "prod"
  customer_name = "customer1"

  storage = 150
}
 */

 module "cdn" {
  source = "./modules/cloudfront"

  api_gateway_domain = module.api_gateway.invoke_domain

  tags = var.tags
}

module "apigateway" {
  source = "./modules/apigateway"

  environment = "dev"

  alb_arn      = module.alb.arn
  alb_dns_name = module.alb.dns_name

  cognito_user_pool_arns = module.cognito.pool_arns

  cloudwatch_log_group_arn = module.logs.api_gateway_arn
  tags = var.tags

}
