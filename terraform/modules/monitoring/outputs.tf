output "sns_topic_arn" {
  value = aws_sns_topic.alerts.arn
}

output "access_log_group" {
  value = aws_cloudwatch_log_group.nginx_access.name
}

output "error_log_group" {
  value = aws_cloudwatch_log_group.nginx_error.name
}