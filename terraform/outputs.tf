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