variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version (must be supported by EKS)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets for the control plane ENIs and nodes"
  type        = list(string)
}

variable "admin_cidrs" {
  description = "CIDRs allowed to reach the public API endpoint (e.g. your IP/32)"
  type        = list(string)
}

variable "cluster_admin_arns" {
  description = "IAM principals granted cluster-admin via EKS access entries"
  type        = list(string)
}

variable "general_instance_types" {
  description = "Instance types for the general (spot) pool"
  type        = list(string)
  default     = ["t3.medium", "t3a.medium"]
}

variable "latency_instance_type" {
  description = "Instance type for the latency-critical (on-demand) pool"
  type        = string
  default     = "c6i.large"
}
