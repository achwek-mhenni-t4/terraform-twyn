
resource "aws_api_gateway_rest_api" "twyn" {
  name        = "${var.environment}-twyn-api"
  description = "TWYN Orchestrator REST API"

  /* endpoint_configuration {
    types = ["REGIONAL"]
  } */

  tags = var.tags
}


resource "aws_api_gateway_vpc_link" "alb_link" {
  name        = "twyn-alb-link"
  target_arns = [var.alb_arn]
}
resource "aws_api_gateway_resource" "proxy" {
  rest_api_id = aws_api_gateway_rest_api.twyn.id
  parent_id   = aws_api_gateway_rest_api.twyn.root_resource_id
  path_part   = "{proxy+}"
}
resource "aws_api_gateway_authorizer" "cognito" {
  name            = "${var.environment}-cognito-authorizer"
  rest_api_id     = aws_api_gateway_rest_api.twyn.id
  type            = "COGNITO_USER_POOLS"
provider_arns = var.cognito_user_pool_arns
  identity_source = "method.request.header.Authorization"
}
resource "aws_api_gateway_method" "root_any" {
  rest_api_id   = aws_api_gateway_rest_api.twyn.id
  resource_id   = aws_api_gateway_rest_api.twyn.root_resource_id
  http_method   = "ANY"
  authorization = "COGNITO_USER_POOLS"
  authorizer_id = aws_api_gateway_authorizer.cognito.id
}

resource "aws_api_gateway_method" "proxy_any" {
  rest_api_id   = aws_api_gateway_rest_api.twyn.id
  resource_id   = aws_api_gateway_resource.proxy.id
  http_method   = "ANY"
  authorization = "COGNITO_USER_POOLS"
  authorizer_id = aws_api_gateway_authorizer.cognito.id

  request_parameters = {
    "method.request.path.proxy" = true
  }
}

resource "aws_api_gateway_integration" "alb" {
  rest_api_id = aws_api_gateway_rest_api.twyn.id
  resource_id = aws_api_gateway_resource.proxy.id
  http_method = aws_api_gateway_method.proxy_any.http_method

  integration_http_method = "POST"
  type                    = "HTTP"

  uri = "http://${var.alb_dns_name}/{proxy}"

  connection_type = "VPC_LINK"
  connection_id = aws_api_gateway_vpc_link.alb_link.id

  request_parameters = {
    "integration.request.path.proxy"            = "method.request.path.proxy"
    "integration.request.header.x-client-id"    = "context.authorizer.claims.client_id"
  }  


}


resource "aws_api_gateway_deployment" "twyn" {
  rest_api_id = aws_api_gateway_rest_api.twyn.id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.proxy.id,
      aws_api_gateway_method.proxy_any.id,
      aws_api_gateway_integration.alb.id
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}


resource "aws_api_gateway_stage" "twyn" {
  rest_api_id   = aws_api_gateway_rest_api.twyn.id
  deployment_id = aws_api_gateway_deployment.twyn.id
  stage_name    = var.environment

  access_log_settings {
    destination_arn = var.cloudwatch_log_group_arn
    format = jsonencode({
      requestId      = "$context.requestId"
      ip             = "$context.identity.sourceIp"
      caller         = "$context.identity.caller"
      user           = "$context.identity.user"
      requestTime    = "$context.requestTime"
      httpMethod     = "$context.httpMethod"
      resourcePath   = "$context.resourcePath"
      status         = "$context.status"
      protocol       = "$context.protocol"
      responseLength = "$context.responseLength"
    })
  }

  tags = var.tags
}

resource "aws_api_gateway_api_key" "dev" {
  name = "${var.environment}-twyn-key"
}

resource "aws_api_gateway_usage_plan_key" "dev" {
  key_id        = aws_api_gateway_api_key.dev.id
  key_type      = "API_KEY"
  usage_plan_id = aws_api_gateway_usage_plan.twyn.id
}

resource "aws_api_gateway_usage_plan" "twyn" {
  name = "${var.environment}-twyn-usage-plan"

  throttle_settings {
    burst_limit = var.burst_limit
    rate_limit  = var.rate_limit
  }

  api_stages {
    api_id = aws_api_gateway_rest_api.twyn.id
    stage  = aws_api_gateway_stage.twyn.stage_name
  }

  tags = var.tags
}



resource "aws_api_gateway_method_settings" "all" {
  rest_api_id = aws_api_gateway_rest_api.twyn.id
  stage_name  = aws_api_gateway_stage.twyn.stage_name
  method_path = "*/*"

  settings {
    metrics_enabled        = true
    logging_level          = "ERROR"
    data_trace_enabled     = false
    throttling_rate_limit  = var.rate_limit
    throttling_burst_limit = var.burst_limit
  }
}
