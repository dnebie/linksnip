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

data "archive_file" "stats_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/stats.py"
  output_path = "${path.module}/lambda/stats.zip"
}

# Fonction Lambda 1 : shorten
resource "aws_lambda_function" "shorten" {
  filename         = data.archive_file.shorten_zip.output_path
  function_name    = "linksnip-shorten"
  role             = aws_iam_role.shorten_exec.arn
  handler          = "shorten.lambda_handler"
  source_code_hash = data.archive_file.shorten_zip.output_base64sha256
  runtime          = "python3.12"
  depends_on       = [aws_iam_role_policy.shorten_dynamodb_put]
  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.links.name
    }
  }
}

# Fonction Lambda 2 : redirect
resource "aws_lambda_function" "redirect" {
  filename         = data.archive_file.redirect_zip.output_path
  function_name    = "linksnip-redirect"
  role             = aws_iam_role.redirect_exec.arn
  handler          = "redirect.lambda_handler"
  source_code_hash = data.archive_file.redirect_zip.output_base64sha256
  runtime          = "python3.12"
  depends_on       = [aws_iam_role_policy.redirect_dynamodb_update]
  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.links.name
    }
  }
}

# Fonction Lambda 3 : stats
resource "aws_lambda_function" "stats" {
  filename         = data.archive_file.stats_zip.output_path
  function_name    = "linksnip-stats"
  role             = aws_iam_role.stats_exec.arn
  handler          = "stats.lambda_handler"
  source_code_hash = data.archive_file.stats_zip.output_base64sha256
  runtime          = "python3.12"
  depends_on       = [aws_iam_role_policy.stats_dynamodb_get]
  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.links.name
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

# Intégration et route GET /stats/{code}
resource "aws_apigatewayv2_integration" "stats_integration" {
  api_id                 = aws_apigatewayv2_api.linksnip_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.stats.invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "stats_route" {
  api_id    = aws_apigatewayv2_api.linksnip_api.id
  route_key = "GET /stats/{code}"
  target    = "integrations/${aws_apigatewayv2_integration.stats_integration.id}"
}

resource "aws_lambda_permission" "api_gw_stats" {
  statement_id  = "AllowExecutionFromAPIGatewayStats"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.stats.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.linksnip_api.execution_arn}/*/*"
}
