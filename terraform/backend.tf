terraform {
  backend "s3" {
    bucket       = "citius-prod-tfstate-654654368507"
    key          = "prod/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}