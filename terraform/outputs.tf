output "aws_account_id" {
  description = "AWS account used for deployment"
  value       = data.aws_caller_identity.current.account_id
}

output "aws_region" {
  description = "AWS deployment region"
  value       = data.aws_region.current.region
}

output "resource_name_prefix" {
  description = "Common naming prefix for AWS resources"
  value       = local.name_prefix
}
output "vpc_id" {
  description = "Production VPC ID"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.networking.private_subnet_ids
}
output "alb_dns_name" {
  description = "Application Load Balancer DNS name"
  value       = module.alb.alb_dns_name
}

output "application_url" {
  description = "HTTPS application URL"
  value       = "https://${module.alb.alb_dns_name}"
}

output "asg_name" {
  description = "Application Auto Scaling Group"
  value       = module.compute.asg_name
}

output "launch_template_id" {
  description = "EC2 launch template ID"
  value       = module.compute.launch_template_id
}
output "sns_topic_arn" {
  description = "SNS monitoring notification topic"
  value       = module.monitoring.sns_topic_arn
}