# Stage 2 outputs support participant commands and provide dimensions for the
# CloudWatch metrics created by stage 3.

# Open this URL or use it with curl to reach the application through the ALB.
output "application_url" {
  description = "Public URL for the Muyu application."
  value       = "http://${aws_lb.main.dns_name}"
}

# CloudWatch identifies ALB resources with ARN suffix metric dimensions.
output "alb_arn_suffix" {
  description = "ALB CloudWatch metric dimension."
  value       = aws_lb.main.arn_suffix
}

output "target_group_arn_suffix" {
  description = "Target group CloudWatch metric dimension."
  value       = aws_lb_target_group.app.arn_suffix
}

# These names identify the service for AWS CLI commands and ECS metrics.
output "cluster_name" {
  description = "ECS cluster name."
  value       = aws_ecs_cluster.main.name
}

output "service_name" {
  description = "ECS service name."
  value       = aws_ecs_service.app.name
}

# Stage 3 uses the log-group name in its Logs Insights dashboard widget.
output "log_group_name" {
  description = "CloudWatch application log group."
  value       = aws_cloudwatch_log_group.app.name
}
