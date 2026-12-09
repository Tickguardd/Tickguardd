terraform {
  required_version = ">= 1.10"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
}

locals {
  tags = { Project = "tickguard", Env = "local", ManagedBy = "terraform" }
}

provider "aws" {
  region                      = "eu-west-2"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
  s3_use_path_style           = true

  endpoints {
    s3  = "http://localhost:4566"
    ecr = "http://localhost:4566"
    iam = "http://localhost:4566"
    kms = "http://localhost:4566"
    sts = "http://localhost:4566"
  }

  default_tags { tags = local.tags }
}

module "state" {
  source      = "../../modules/s3-state"
  bucket_name = "tickguard-tfstate-local"
}

module "ecr" {
  source       = "../../modules/ecr"
  repositories = ["frontend", "backend"]
}
