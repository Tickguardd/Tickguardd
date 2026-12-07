provider "aws" {
  region = var.region
  default_tags {
    tags = { Project = "tickguard", Env = "aws-dev", ManagedBy = "terraform" }
  }
}

locals {
  name = "tickguard-dev"
}

module "vpc" {
  source = "../../modules/vpc"
  name   = local.name
  cidr   = "10.20.0.0/16"
}

module "eks" {
  source             = "../../modules/eks"
  cluster_name       = local.name
  kubernetes_version = var.kubernetes_version
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnets
  admin_cidrs        = var.admin_cidrs
  cluster_admin_arns = var.cluster_admin_arns
}

module "ecr" {
  source       = "../../modules/ecr"
  repositories = ["frontend", "backend"]
}
