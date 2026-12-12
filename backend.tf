# Empaqueter automatiquement les scripts Python en fichiers ZIP
data "archive_file" "shorten_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/shorten.py"
  output_path = "${path.module}/lambda/shorten.zip"
}

data "archive_file" "redirect_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/redirect.py"
  output_path = "${path.module}/lambda/redirect.zip"
}

# Rôle IAM minimal pour exécuter Lambda et écrire dans CloudWatch Logs
resource "aws_iam_role" "lambda_exec" {
  name = "linksnip-lambda-exec-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Fonction Lambda 1 : shorten
resource "aws_lambda_function" "shorten" {
  filename         = data.archive_file.shorten_zip.output_path
  function_name    = "linksnip-shorten"
  role             = aws_iam_role.lambda_exec.arn
  handler          = "shorten.lambda_handler"
  source_code_hash = data.archive_file.shorten_zip.output_base64sha256
  runtime          = "python3.12"
  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.linksnip_urls.name
    }
  }
}

# Fonction Lambda 2 : redirect
resource "aws_lambda_function" "redirect" {
  filename         = data.archive_file.redirect_zip.output_path
  function_name    = "linksnip-redirect"
  role             = aws_iam_role.lambda_exec.arn
  handler          = "redirect.lambda_handler"
  source_code_hash = data.archive_file.redirect_zip.output_base64sha256
  runtime          = "python3.12"
  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.linksnip_urls.name
    }
  }
}

# API Gateway HTTP (v2) avec CORS activé pour le site S3
resource "aws_apigatewayv2_api" "linksnip_api" {
  name          = "linksnip-http-api"
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = ["http://${aws_s3_bucket_website_configuration.linksnip_website.website_endpoint}"]
    allow_methods = ["POST", "GET", "OPTIONS"]
    allow_headers = ["Content-Type"]
  }
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.linksnip_api.id
  name        = "$default"
  auto_deploy = true
}

# Intégration et route POST /shorten
resource "aws_apigatewayv2_integration" "shorten_integration" {
  api_id                 = aws_apigatewayv2_api.linksnip_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.shorten.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "shorten_route" {
  api_id    = aws_apigatewayv2_api.linksnip_api.id
  route_key = "POST /shorten"
  target    = "integrations/${aws_apigatewayv2_integration.shorten_integration.id}"
}

resource "aws_lambda_permission" "api_gw_shorten" {
  statement_id  = "AllowExecutionFromAPIGatewayShorten"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.shorten.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.linksnip_api.execution_arn}/*/*"
}

# Intégration et route GET /{code}
resource "aws_apigatewayv2_integration" "redirect_integration" {
  api_id                 = aws_apigatewayv2_api.linksnip_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.redirect.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "redirect_route" {
  api_id    = aws_apigatewayv2_api.linksnip_api.id
  route_key = "GET /{code}"
  target    = "integrations/${aws_apigatewayv2_integration.redirect_integration.id}"
}

resource "aws_lambda_permission" "api_gw_redirect" {
  statement_id  = "AllowExecutionFromAPIGatewayRedirect"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.redirect.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.linksnip_api.execution_arn}/*/*"
}
