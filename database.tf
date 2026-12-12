# Table DynamoDB "links" avec clé de partition "code" (String) et capacité à la demande
resource "aws_dynamodb_table" "links" {
  name         = "links"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "code"

  attribute {
    name = "code"
    type = "S"
  }

  server_side_encryption {
    enabled = true
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = {
    Project     = "LinkSnip"
    Environment = "Week3-DynamoDB"
    ManagedBy   = "Terraform"
  }
}

# Rôle IAM dédié à Lambda shorten (PutItem uniquement sur la table links)
resource "aws_iam_role" "shorten_exec" {
  name = "linksnip-shorten-exec-role"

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

resource "aws_iam_role_policy_attachment" "shorten_logs" {
  role       = aws_iam_role.shorten_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "shorten_dynamodb_put" {
  name = "linksnip-shorten-dynamodb-put"
  role = aws_iam_role.shorten_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "AllowPutItemOnly"
      Effect   = "Allow"
      Action   = ["dynamodb:PutItem"]
      Resource = aws_dynamodb_table.links.arn
    }]
  })
}

# Rôle IAM dédié à Lambda redirect (GetItem uniquement sur la table links)
resource "aws_iam_role" "redirect_exec" {
  name = "linksnip-redirect-exec-role"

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

resource "aws_iam_role_policy_attachment" "redirect_logs" {
  role       = aws_iam_role.redirect_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "redirect_dynamodb_get" {
  name = "linksnip-redirect-dynamodb-get"
  role = aws_iam_role.redirect_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "AllowGetItemOnly"
      Effect   = "Allow"
      Action   = ["dynamodb:GetItem"]
      Resource = aws_dynamodb_table.links.arn
    }]
  })
}
