output "website_url" {
  description = "Live URL of the LinkSnip static website hosted on Amazon S3"
  value       = "http://${aws_s3_bucket_website_configuration.linksnip_website.website_endpoint}"
}
