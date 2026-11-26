variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-2"
}

variable "github_repo" {
  description = "GitHub repository allowed to use the CI roles"
  type        = string
  default     = "Tickguardd/Tickguardd"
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
