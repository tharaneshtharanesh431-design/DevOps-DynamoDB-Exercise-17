# ── Input Variables ───────────────────────────────────────────────

variable "aws_region" {
  type        = string
  description = "AWS Region to deploy resources"
  default     = "ap-southeast-2"
}

variable "cluster_name" {
  type        = string
  description = "Name of the EKS Cluster"
  default     = "eks-dev"
}

variable "environment" {
  type        = string
  description = "Environment name (e.g. dev, prod)"
  default     = "dev"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for public subnets"
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private subnets"
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "availability_zones" {
  type        = list(string)
  description = "Availability zones to distribute subnets"
  default     = ["ap-southeast-2a", "ap-southeast-2b"]
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version for the EKS Cluster"
  default     = "1.31"
}

variable "instance_types" {
  type        = list(string)
  description = "EC2 instance types for the Managed Node Group"
  default     = ["t3.medium"]
}

variable "desired_size" {
  type        = number
  description = "Desired number of worker nodes"
  default     = 2
}

variable "min_size" {
  type        = number
  description = "Minimum number of worker nodes"
  default     = 1
}

variable "max_size" {
  type        = number
  description = "Maximum number of worker nodes"
  default     = 4
}
