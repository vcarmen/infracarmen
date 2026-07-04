# Stage 3 outputs identify the finished dashboard and provide a direct console link.

# The name is useful for AWS CLI commands or manual cleanup checks.
output "dashboard_name" {
  description = "CloudWatch dashboard name."
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}

# Open this region-specific URL to view all workshop metrics and logs together.
output "dashboard_url" {
  description = "AWS Console link to the CloudWatch dashboard."
  value       = "https://us-east-1.console.aws.amazon.com/cloudwatch/home?region=us-east-1#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}"
}
