resource "aws_security_group" "ecs" {
  name   = "ecs-sg"
  vpc_id = var.vpc_id
}

resource "aws_security_group_rule" "ecs_inbound" {
  for_each = var.ecs_ingress_rules

  type                     = "ingress"
  from_port                = each.value.port
  to_port                  = each.value.port
  protocol                 = each.value.protocol
  source_security_group_id = each.value.source_sg
  security_group_id        = aws_security_group.ecs.id
}



resource "aws_security_group" "rds" {
  vpc_id = var.vpc_id
}
resource "aws_security_group_rule" "postgres_from_ecs" {
 
}


resource "aws_security_group" "ec2" {
  vpc_id = var.vpc_id
}



