output "ecs_sg" { value = aws_security_group.ecs.id }
output "rds_sg" { value = aws_security_group.rds.id }
output "ec2_sg" { value = aws_security_group.ec2.id }