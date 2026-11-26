variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-2"
}

variable "github_subject_prefix" {
  description = "OIDC sub prefix for Tickguardd/Tickguardd (immutable subject format)"
  type        = string
  default     = "repo:Tickguardd@360893493/Tickguardd@1472383929"
}

variable "monthly_budget_usd" {
  description = "Monthly cost budget in USD"
  type        = number
  default     = 40
}

variable "alert_email" {
  description = "Email address for budget alerts"
  type        = string
}
