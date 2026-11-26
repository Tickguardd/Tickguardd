terraform {
  backend "s3" {
    bucket       = "tickguard-tfstate-743676310994"
    key          = "bootstrap/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}
