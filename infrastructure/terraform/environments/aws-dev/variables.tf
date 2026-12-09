variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-2"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version"
  type        = string
}

variable "admin_cidrs" {
  description = "CIDRs allowed to reach the EKS public endpoint"
  type        = list(string)
  sensitive   = true
}

variable "cluster_admin_arns" {
  description = "IAM principals with cluster-admin access"
  type        = list(string)
}
