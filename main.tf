terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

resource "aws_s3_bucket" "linksnip_site" {
  bucket        = "linksnip-nebie-cloud-portfolio-2026"
  force_destroy = true

  tags = {
    Project     = "LinkSnip"
    Environment = "Week1-StaticWeb"
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_website_configuration" "linksnip_website" {
  bucket = aws_s3_bucket.linksnip_site.id

  index_document {
    suffix = "index.html"
  }
}

resource "aws_s3_bucket_public_access_block" "linksnip_public_access" {
  bucket = aws_s3_bucket.linksnip_site.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "linksnip_public_read" {
  bucket     = aws_s3_bucket.linksnip_site.id
  depends_on = [aws_s3_bucket_public_access_block.linksnip_public_access]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.linksnip_site.arn}/*"
      }
    ]
  })
}

resource "aws_s3_object" "index_html" {
  bucket       = aws_s3_bucket.linksnip_site.id
  key          = "index.html"
  source       = "${path.module}/site/index.html"
  content_type = "text/html"
  etag         = filemd5("${path.module}/site/index.html")
}

resource "aws_s3_object" "style_css" {
  bucket       = aws_s3_bucket.linksnip_site.id
  key          = "style.css"
  source       = "${path.module}/site/style.css"
  content_type = "text/css"
  etag         = filemd5("${path.module}/site/style.css")
}

resource "aws_s3_object" "app_js" {
  bucket       = aws_s3_bucket.linksnip_site.id
  key          = "app.js"
  source       = "${path.module}/site/app.js"
  content_type = "application/javascript"
  etag         = filemd5("${path.module}/site/app.js")
}