data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

# Networking
module "networking" {
  source = "./modules/networking"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

# Security groups
module "security" {
  source = "./modules/security"

  name_prefix = local.name_prefix
  vpc_id      = module.networking.vpc_id
}

# IAM role and instance profile
module "iam" {
  source = "./modules/iam"

  name_prefix = local.name_prefix
}