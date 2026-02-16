output "user_pool_tier1_id" {
  description = "The ID of the Cognito User Pool Tier 1"
  value       = aws_cognito_user_pool.tier1.id 
}
output "user_pool_tier2_id" {
  description = "The ID of the Cognito User Pool Tier 2"
  value       = aws_cognito_user_pool.tier2.id 
}


output "user_pool_tier1arn" {
  description = "The ARN of the Cognito User Pool Tier 1"
  value       = aws_cognito_user_pool.tier1.arn 
}
output "user_pool_tier2arn" {
  description = "The ARN of the Cognito User Pool Tier 2"
  value       = aws_cognito_user_pool.tier2.arn 
}

output "client1_id" {
  description = "The ID of the Cognito User Pool Client"
  value       = aws_cognito_user_pool_client.tier1_customers.id  
}
output "client2_id" {
  description = "The ID of the Cognito User Pool Client"
  value       = aws_cognito_user_pool_client.tier2_customers.id  
}


output "resource_server_identifier" {
  value = aws_cognito_resource_server.tier1
}

output "clients" {
  value = {
    for k, v in aws_cognito_user_pool_client.customers :
    k => {
      id     = v.id
      secret = v.client_secret
    }
  }
  sensitive = true
}
output "pool_arns" {
  value = [
    aws_cognito_user_pool.tier1.arn,
    aws_cognito_user_pool.tier2.arn
  ]
}
#output "default_scope" {}