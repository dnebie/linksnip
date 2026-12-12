# Table DynamoDB Serverless (Facturation à la demande = 0 $ dans le Free Tier)
resource "aws_dynamodb_table" "linksnip_urls" {
  name         = "linksnip-urls"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "short_code"

  attribute {
    name = "short_code"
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

# Politique IAM moindre privilège : uniquement PutItem, GetItem et UpdateItem sur cette table
resource "aws_iam_role_policy" "lambda_dynamodb_policy" {
  name = "linksnip-lambda-dynamodb-policy"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowDynamoDBReadWrite"
        Effect = "Allow"
        Action = [
          "dynamodb:PutItem",
          "dynamodb:GetItem",
          "dynamodb:UpdateItem"
        ]
        Resource = aws_dynamodb_table.linksnip_urls.arn
      }
    ]
  })
}
