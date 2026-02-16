output "rest_api_id" {
  value = aws_api_gateway_rest_api.twyn.id
}



output "execution_arn" {
  value = aws_api_gateway_rest_api.twyn.execution_arn
}

output "vpc_link_id" {
  value = aws_api_gateway_vpc_link.twyn.id
}
output "invoke_domain" {
  value = replace(aws_api_gateway_stage.twyn.invoke_url, "https://", "")
}
