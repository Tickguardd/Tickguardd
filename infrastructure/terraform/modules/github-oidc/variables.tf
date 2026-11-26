variable "name_prefix" {
  description = "Prefix for role names"
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN of the existing token.actions.githubusercontent.com OIDC provider"
  type        = string
}

variable "subject_prefix" {
  description = "OIDC sub prefix (immutable format: repo:owner@id/repo@id)"
  type        = string
}

variable "apply_environment" {
  description = "GitHub environment allowed to assume the apply role"
  type        = string
}

variable "state_bucket_arn" {
  description = "ARN of the Terraform state bucket"
  type        = string
}

variable "state_kms_key_arn" {
  description = "ARN of the KMS key that encrypts the state bucket"
  type        = string
}
