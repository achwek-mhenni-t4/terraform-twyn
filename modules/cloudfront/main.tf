resource "aws_cloudfront_distribution" "api" {
  enabled = true

  origin {
    domain_name = var.api_gateway_domain
    origin_id   = "api-origin"
  }

  default_cache_behavior {
    target_origin_id       = "api-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET","HEAD","OPTIONS","POST","PUT","PATCH","DELETE"]
    cached_methods  = ["GET","HEAD"]

    forwarded_values {
      query_string = true
      headers = ["*"]
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = var.tags
}
