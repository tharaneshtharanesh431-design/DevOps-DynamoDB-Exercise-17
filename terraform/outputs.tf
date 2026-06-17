# ── Terraform Outputs ──────────────────────────────────────────────

output "vpc_id" {
  value       = aws_vpc.main.id
  description = "The ID of the created VPC"
}

output "eks_cluster_name" {
  value       = aws_eks_cluster.main.name
  description = "The name of the EKS Cluster"
}

output "eks_cluster_endpoint" {
  value       = aws_eks_cluster.main.endpoint
  description = "The endpoint URL for the EKS Cluster"
}

output "eks_oidc_issuer_url" {
  value       = aws_eks_cluster.main.identity[0].oidc[0].issuer
  description = "The EKS cluster OIDC issuer URL"
}

output "eks_oidc_provider_arn" {
  value       = aws_iam_openid_connect_provider.eks.arn
  description = "The ARN of the OIDC provider"
}

output "irsa_role_arn" {
  value       = aws_iam_role.irsa_dynamodb.arn
  description = "The IAM Role ARN to use in the Kubernetes ServiceAccount annotation"
}

output "dynamodb_table_name" {
  value       = aws_dynamodb_table.demo.name
  description = "The name of the DynamoDB table"
}
