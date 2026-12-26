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

# Application Load Balancer
module "alb" {
  source = "./modules/alb"

  name_prefix       = local.name_prefix
  vpc_id            = module.networking.vpc_id
  public_subnet_ids = module.networking.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
  certificate_arn   = var.certificate_arn

  depends_on = [
    module.networking,
    module.security
  ]
}

# EC2 and Auto Scaling
module "compute" {
  source = "./modules/compute"

  name_prefix           = local.name_prefix
  private_subnet_ids    = module.networking.private_subnet_ids
  app_sg_id             = module.security.app_sg_id
  instance_profile_name = module.iam.instance_profile_name
  target_group_arn      = module.alb.target_group_arn

  instance_type    = var.instance_type
  min_size         = 2
  desired_capacity = 2
  max_size         = 4

  depends_on = [
    module.networking,
    module.security,
    module.iam,
    module.alb
  ]
}
# CloudWatch monitoring
module "monitoring" {
  source = "./modules/monitoring"

  name_prefix             = local.name_prefix
  asg_name                = module.compute.asg_name
  alb_arn_suffix          = module.alb.alb_arn_suffix
  target_group_arn_suffix = module.alb.target_group_arn_suffix
  notification_email      = var.notification_email
}