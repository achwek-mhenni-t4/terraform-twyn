


resource "aws_dynamodb_table" "customers" {
  name         = "${var.table_name}-${var.environment}"
  billing_mode = "PAY_PER_REQUEST"

  hash_key = "client_id"

  attribute {
    name = "client_id"
    type = "S"
  }


  server_side_encryption {
    enabled = true
  }

  point_in_time_recovery {
    enabled = true
  } #(for data protection and restoration)

  tags = merge(
    var.tags,
    {
      Environment = var.environment
      Name        = "${var.table_name}-${var.environment}"
    }
  )
}



resource "aws_cloudtrail" "dynamodb_audit_trail" {
  name                          = "${var.table_name}-${var.environment}-audit"
  s3_bucket_name                = aws_s3_bucket.cloudtrail_bucket.id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_logging                = true
}

resource "aws_s3_bucket" "cloudtrail_bucket" {
  bucket = "${var.table_name}-${var.environment}-cloudtrail-logs"

  force_destroy = true
  event_selector {
  read_write_type           = "All"
  include_management_events = true

  data_resource {
    type   = "AWS::DynamoDB::Table"
    values = [aws_dynamodb_table.customers.arn]
  }
}


  tags = var.tags
}

resource "aws_s3_bucket_versioning" "cloudtrail_versioning" {
  bucket = aws_s3_bucket.cloudtrail_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_policy" "cloudtrail_policy" {
  bucket = aws_s3_bucket.cloudtrail_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AWSCloudTrailAclCheck"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = aws_s3_bucket.cloudtrail_bucket.arn
      },
      {
        Sid       = "AWSCloudTrailWrite"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.cloudtrail_bucket.arn}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}
