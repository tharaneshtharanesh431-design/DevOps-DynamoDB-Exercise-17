# ── DynamoDB Table ─────────────────────────────────────────────────
resource "aws_dynamodb_table" "demo" {
  name         = "eks-irsa-demo-table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = {
    Name        = "eks-irsa-demo-table"
    Environment = var.environment
  }
}
