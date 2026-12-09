provider "aws" {
  region = var.region
  default_tags {
    tags = { Project = "tickguard", Env = "shared", Stack = "bootstrap", ManagedBy = "terraform" }
  }
}

data "aws_caller_identity" "current" {}

# Reuse the GitHub OIDC provider that already exists in this account
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

module "state" {
  source      = "../modules/s3-state"
  bucket_name = "tickguard-tfstate-${data.aws_caller_identity.current.account_id}"
}

module "github_oidc" {
  source            = "../modules/github-oidc"
  name_prefix       = "tickguard"
  oidc_provider_arn = data.aws_iam_openid_connect_provider.github.arn
  subject_prefix    = var.github_subject_prefix
  apply_environment = "aws-dev"
  state_bucket_arn  = module.state.bucket_arn
  state_kms_key_arn = module.state.kms_key_arn

  # Repos are created by environments/aws-dev (module "ecr"), so match by pattern
  ecr_push_branch            = "main"
  ecr_repository_arn_pattern = "arn:aws:ecr:${var.region}:${data.aws_caller_identity.current.account_id}:repository/tickguard/*"
}

resource "aws_budgets_budget" "tickguard" {
  name         = "tickguard-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.monthly_budget_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  dynamic "notification" {
    for_each = [50, 80, 100]
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = notification.value
      threshold_type             = "PERCENTAGE"
      notification_type          = "ACTUAL"
      subscriber_email_addresses = [var.alert_email]
    }
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.alert_email]
  }
}
