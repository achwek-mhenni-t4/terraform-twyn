
resource "aws_lb" "internal" {
  name               = "alb-${var.lb-name}-internal-${var.environment}"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_internal.id]
  subnets            = var.private_subnet_ids

  enable_deletion_protection = true
  

  tags = merge(
    var.tags,
    {
      Name        = "alb-${var.lb-name}-internal-${var.environment}"
      Environment = var.environment
    }
  )
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.internal.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "Not Found"
      status_code  = "404"
    }
  }
}

resource "aws_security_group" "alb_internal" {
  name        = "sg-${var.lb-name}-internal-alb-${var.environment}"
  description = "Security group for internal TWYN ALB"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow traffic from VPC"
    from_port   = 0
    to_port     = 0
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name        = "sg-${var.lb-name}-internal-alb-${var.environment}"
      Environment = var.environment
    }
  )
}

resource "aws_lb_target_group" "twyn_api_main" {
  name        = "tg-tier1-twyn-api-main-${var.environment}"
  port        = var.service_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    path                = "/health"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200,202,400,401,403,404"
  }

  tags = var.tags
}

resource "aws_lb_target_group" "twyn_api_billing" {
  name        = "tg-tier1-twyn-api-billing-${var.environment}"
  port        = var.service_port

  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    path                = "/health"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200,202,400,401,403,404"
  }

  tags = var.tags
}
#Biometric API


resource "aws_lb_listener_rule" "biometric" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 10

  condition {
    path_pattern {
      values = ["/biometric/*"]
    }
  }

/*   condition {
    http_header {
      http_header_name = var.client_id_header
      values           = ["*"]
    }
  } */

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.twyn_api_main.arn
  }
}
#Billing / Query API
resource "aws_lb_listener_rule" "billing" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 20

  condition {
    path_pattern {
      values = ["/billing/*"]
    }
  }

  /* condition {
    http_header {
      http_header_name = var.client_id_header
      values           = ["*"]
    }
  } */

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.twyn_api_billing.arn
  }
}



