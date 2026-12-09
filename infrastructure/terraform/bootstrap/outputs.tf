output "state_bucket" { value = module.state.bucket_name }
output "state_kms_key_arn" { value = module.state.kms_key_arn }
output "ci_plan_role_arn" { value = module.github_oidc.plan_role_arn }
output "ci_apply_role_arn" { value = module.github_oidc.apply_role_arn }
