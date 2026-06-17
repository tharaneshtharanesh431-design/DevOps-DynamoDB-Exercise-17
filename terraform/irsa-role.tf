# ── IAM Role for EKS Service Account (IRSA) ────────────────────────
resource "aws_iam_role" "irsa_dynamodb" {
  name = "${var.cluster_name}-irsa-dynamodb-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = aws_iam_openid_connect_provider.eks.arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          # Restrict role assumption to our specific namespace and service account name
          "${replace(aws_iam_openid_connect_provider.eks.url, "https://", "")}:sub" = "system:serviceaccount:irsa-demo:irsa-demo-sa"
          "${replace(aws_iam_openid_connect_provider.eks.url, "https://", "")}:aud" = "sts.amazonaws.com"
        }
      }
    }]
  })

  tags = {
    Name        = "${var.cluster_name}-irsa-dynamodb-role"
    Environment = var.environment
  }
}

# Attach DynamoDB access policy to the IRSA IAM Role
resource "aws_iam_role_policy_attachment" "irsa_dynamodb_attach" {
  policy_arn = aws_iam_policy.dynamodb_access.arn
  role       = aws_iam_role.irsa_dynamodb.name
}
