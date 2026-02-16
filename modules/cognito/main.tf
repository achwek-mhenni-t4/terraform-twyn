resource "aws_cognito_user_pool" "tier1" {
  name = "${var.environment}-twyn-tier1"
  advanced_security_mode = "AUDIT"
}

resource "aws_cognito_user_pool" "tier2" {
  name = "${var.environment}-twyn-tier2"
  advanced_security_mode = "AUDIT"
}

resource "aws_cognito_resource_server" "tier1" {
  identifier   = "twyn-api"
  name         = "Twyn API"
  user_pool_id = aws_cognito_user_pool.tier1.id

  scope {
    scope_name        = "default"
    scope_description = "Default scope"
  }
}

resource "aws_cognito_resource_server" "tier2" {
  identifier   = "twyn-api"
  name         = "Twyn API"
  user_pool_id = aws_cognito_user_pool.tier2.id

  scope {
    scope_name        = "default"
    scope_description = "Default scope"
  }
}

resource "aws_cognito_user_pool_client" "tier1_customers" {
  for_each = toset(var.tier1_customers)

  name                         = each.key
  user_pool_id                 = aws_cognito_user_pool.tier1.id
  generate_secret              = true
  allowed_oauth_flows          = ["client_credentials"]
  allowed_oauth_scopes         = ["twyn-api/default"]
  allowed_oauth_flows_user_pool_client = true
   #access_token_validity  = var.access_token_validity_minutes
  token_validity_units {
    access_token = "minutes"
  }

 /*
 tags = merge(var.tags, {
    Customer = each.value.name
  })}*/



resource "aws_cognito_user_pool_client" "tier2_customers" {
  for_each = toset(var.tier2_customers)

  name                         = each.key
  user_pool_id                 = aws_cognito_user_pool.tier2.id
  generate_secret              = true
  allowed_oauth_flows          = ["client_credentials"]
  allowed_oauth_scopes         =  ["twyn-api/default"]
  allowed_oauth_flows_user_pool_client = true
    access_token_validity  = var.access_token_validity_minutes
  token_validity_units {
    access_token = "minutes"
  }
 }


  /*tags = merge(var.tags, {
    Customer = each.value.name
  })} */



output "pool_arns" {
  value = [
    aws_cognito_user_pool.tier1.arn,
    aws_cognito_user_pool.tier2.arn
  ]
}