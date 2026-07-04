# Stage 1 outputs are read by stage 2, stage 3, and workshop CLI commands.

# Networking outputs let stage 2 attach the ALB and ECS tasks to this VPC.
output "vpc_id" {
  description = "Workshop VPC ID."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs used by ALB and ECS."
  value       = aws_subnet.public[*].id
}

output "alb_security_group_id" {
  description = "Security group attached to the ALB."
  value       = aws_security_group.alb.id
}

output "app_security_group_id" {
  description = "Security group attached to ECS tasks."
  value       = aws_security_group.app.id
}

# Database identifiers support the application connection and dashboard metric.
output "db_instance_identifier" {
  description = "RDS identifier used by CloudWatch metrics."
  value       = aws_db_instance.main.identifier
}

output "database_url" {
  description = "Application connection URL. Stored in Terraform state."
  value       = local.database_url
  sensitive   = true
}
