module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  vpc_id     = var.vpc_id
  subnet_ids = var.private_subnet_ids

  # API reachable privately from the VPC, and publicly only from admin IPs
  endpoint_private_access      = true
  endpoint_public_access       = true
  endpoint_public_access_cidrs = var.admin_cidrs

  enabled_log_types                      = ["api", "audit", "authenticator"]
  cloudwatch_log_group_retention_in_days = 7

  # Explicit admins instead of "whoever created the cluster"
  enable_cluster_creator_admin_permissions = false
  access_entries = {
    for i, arn in var.cluster_admin_arns : "admin-${i}" => {
      principal_arn = arn
      policy_associations = {
        admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  }

  addons = {
    coredns                = {}
    kube-proxy             = {}
    vpc-cni                = { before_compute = true }
    eks-pod-identity-agent = { before_compute = true }
  }

  eks_managed_node_groups = {
    general = {
      instance_types = var.general_instance_types
      capacity_type  = "SPOT"
      min_size       = 1
      max_size       = 3
      desired_size   = 2
      labels         = { "tickguard.io/pool" = "general" }
    }

    latency = {
      instance_types = [var.latency_instance_type]
      capacity_type  = "ON_DEMAND" # no spot interruptions on the trading hot path
      min_size       = 1
      max_size       = 1
      desired_size   = 1
      labels         = { "tickguard.io/pool" = "latency-critical" }
      taints = {
        pool = {
          key    = "tickguard.io/pool"
          value  = "latency-critical"
          effect = "NO_SCHEDULE"
        }
      }
    }
  }
}
