# Security groups implement the workshop traffic path:
# internet -> ALB:80 -> ECS:3000 -> PostgreSQL:5432.

# The load balancer is the only resource that accepts public application traffic.
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb"
  description = "Public HTTP to the workshop load balancer"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "${var.project_name}-alb" }
}

# ECS tasks accept application traffic from the ALB and initiate approved egress.
resource "aws_security_group" "app" {
  name        = "${var.project_name}-app"
  description = "Traffic between the ALB, ECS tasks, and RDS"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "${var.project_name}-app" }
}

# The database accepts PostgreSQL connections only from ECS tasks.
resource "aws_security_group" "database" {
  name        = "${var.project_name}-database"
  description = "PostgreSQL from ECS tasks"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "${var.project_name}-database" }
}

# Allow anyone on the internet to reach the workshop's HTTP listener.
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

# Allow the ALB to forward requests only to resources in the app group.
resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 3000
  ip_protocol                  = "tcp"
  to_port                      = 3000
}

# Accept port 3000 only when the source belongs to the ALB group.
resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 3000
  ip_protocol                  = "tcp"
  to_port                      = 3000
}

# ECS needs HTTPS egress to pull the public GHCR image and contact AWS APIs.
resource "aws_vpc_security_group_egress_rule" "app_https" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

# Permit ECS tasks to initiate PostgreSQL connections to the database group.
resource "aws_vpc_security_group_egress_rule" "app_to_database" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.database.id
  from_port                    = 5432
  ip_protocol                  = "tcp"
  to_port                      = 5432
}

# Complete the ECS-to-RDS path by accepting PostgreSQL from the app group.
resource "aws_vpc_security_group_ingress_rule" "database_from_app" {
  security_group_id            = aws_security_group.database.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 5432
  ip_protocol                  = "tcp"
  to_port                      = 5432
}
