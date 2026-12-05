output "state_bucket" { value = module.state.bucket_name }
output "ecr_repositories" { value = module.ecr.repository_urls }
