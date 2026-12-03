terraform {
  backend "s3" {
    bucket       = "cloud5-moetez-terraform-state"
    key          = "prod/terraform.tfstate"
    region       = "eu-west-1"
    encrypt      = true
    use_lockfile = true
  }
}