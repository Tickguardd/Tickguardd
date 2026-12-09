terraform {
  backend "s3" {
    bucket       = "tickguard-tfstate-743676310994"
    key          = "aws-dev/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}
