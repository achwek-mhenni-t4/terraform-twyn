output "arn" {
  value = aws_lb.internal.arn
}

output "dns_name" {
  value = aws_lb.internal.dns_name
}

output "twyn_api_main_tg_arn" {
  value = aws_lb_target_group.twyn_api_main.arn
}

output "twyn_api_billing_tg_arn" {
  value = aws_lb_target_group.twyn_api_billing.arn
}
output "twyn_api_main_tg_name" {
  value = aws_lb_target_group.twyn_api_main.name
}