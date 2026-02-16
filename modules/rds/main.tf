resource "aws_db_subnet_group" "subnet" {
  name       = "${var.environment}-${var.tier}-${var.instance_name}-subnet-group"
  subnet_ids = var.subnets

  tags =
    {
      Name = "${var.environment}-${var.tier}-${var.instance_name}-subnet-group"
      Tier = var.tier
    }
  
}
resource "aws_db_parameter_group" "postgres" {
  name        = "${var.environment}-${var.tier}-${var.instance_name}-params"
  family      = "postgres15"
  description = "Parameter group for ${var.environment} ${var.tier} RDS PostgreSQL"

  parameter {
    name  = "shared_preload_libraries"
    value = "pg_partman_bgw"
  }

  parameter {
    name  = "pg_partman_bgw.interval"
    value = "3600"  
  }

  parameter {
    name  = "pg_partman_bgw.role"
    value = var.master_username
  }
  parameter {
    name  = "pg_partman_bgw.dbname"
    value = var.database_name
  }

  parameter {
    name  = "log_statement"
    value = "none"
  }
  parameter {
    name  = "log_min_duration_statement"
    value = "1000"
  }


  tags = 
    {
      Name = "${var.environment}-${var.tier}-${var.instance_name}-params"
      Tier = var.tier
    }
  
}


resource "aws_db_instance" "postgres" {
  identifier = "${var.environment}-${var.tier}-${var.name}"

  engine            = "postgres"
  engine_version    = var.engine_version
  instance_class    = var.instance_class

  allocated_storage     = var.storage
  max_allocated_storage = var.max_storage
  storage_type          = var.storage_type
  storage_encrypted     = true
  kms_key_id            = var.kms_key_id

  db_subnet_group_name   = aws_db_subnet_group.subnet.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  parameter_group_name   = aws_db_parameter_group.postgres.name

  db_name  = var.database_name
  username = var.master_username
  password = var.master_password
  
  backup_retention_period = 7
  multi_az                = true

  monitoring_interval = 60

  skip_final_snapshot = true

  tags = var.tags
}

resource "aws_security_group" "rds" {
  name        = "${var.environment}-${var.tier}-${var.name}-rds-sg"
  description = "RDS access"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    security_groups = var.allowed_sg_ids
  }
    egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = var.tags
}



resource "aws_cloudwatch_metric_alarm" "database_cpu" {
  count = var.enable_cloudwatch_alarms ? 1 : 0

  alarm_name          = "${var.environment}-${var.tier}-${var.instance_name}-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = var.cpu_alarm_threshold
  alarm_description   = "This metric monitors RDS CPU utilization"
  alarm_actions       = var.alarm_actions

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.postgres.id
  }
}

resource "aws_cloudwatch_metric_alarm" "database_memory" {
  count = var.enable_cloudwatch_alarms ? 1 : 0

  alarm_name          = "${var.environment}-${var.tier}-${var.instance_name}-low-memory"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "FreeableMemory"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = var.memory_alarm_threshold
  alarm_description   = "This metric monitors RDS freeable memory"
  alarm_actions       = var.alarm_actions

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.postgres.id
  }
}

resource "aws_cloudwatch_metric_alarm" "database_storage" {
  count = var.enable_cloudwatch_alarms ? 1 : 0

  alarm_name          = "${var.environment}-${var.tier}-${var.instance_name}-low-storage"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = var.storage_alarm_threshold
  alarm_description   = "This metric monitors RDS free storage space"
  alarm_actions       = var.alarm_actions

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.postgres.id
  }
}