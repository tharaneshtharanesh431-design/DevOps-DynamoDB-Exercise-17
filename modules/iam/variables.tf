variable "cluster_name" {
  description = "Name of the EKS cluster (used to prefix role names)"
  type        = string
}

variable "environment" {
  description = "Environment name: dev or prod"
  type        = string
}