# ── DynamoDB Access IAM Policy ─────────────────────────────────────
resource "aws_iam_policy" "dynamodb_access" {
  name        = "${var.cluster_name}-dynamodb-access"
  description = "Provides least-privilege access (Get/Put/Update) to the demo DynamoDB table"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DynamoDBReadWriteAccess"
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem"
        ]
        Resource = aws_dynamodb_table.demo.arn
      }
    ]
  })

  tags = {
    Name        = "${var.cluster_name}-dynamodb-access"
    Environment = var.environment
  }
}
