output "website_url" {
  description = "Live URL of the LinkSnip static website hosted on Amazon S3"
  value       = "http://${aws_s3_bucket_website_configuration.linksnip_website.website_endpoint}"
}

output "api_url" {
  description = "Base URL of the LinkSnip HTTP API Gateway"
  value       = aws_apigatewayv2_api.linksnip_api.api_endpoint
}
