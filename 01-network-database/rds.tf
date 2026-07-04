# Stage 1 persistence layer. The application data survives ECS task replacement
# because it lives in PostgreSQL rather than the container filesystem.

# RDS requires a subnet group spanning at least two Availability Zones.
resource "aws_db_subnet_group" "main" {
  name       = var.project_name
  subnet_ids = aws_subnet.database[*].id

  tags = { Name = var.project_name }
}

# Generate a password instead of asking participants to choose or commit one.
resource "random_password" "database" {
  length           = 32
  special          = true
  override_special = "-._~"
}

# A small private PostgreSQL instance is sufficient for the short workshop.
resource "aws_db_instance" "main" {
  identifier = "${var.project_name}-postgres"

  allocated_storage      = 20
  storage_type           = "gp3"
  storage_encrypted      = true
  engine                 = "postgres"
  instance_class         = "db.t4g.micro"
  db_name                = "invoice_db"
  username               = "invoice_user"
  password               = random_password.database.result
  port                   = 5432
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]
  publicly_accessible    = false

  # Workshop trade-offs reduce cost and cleanup time. Production databases
  # normally use Multi-AZ, backups, deletion protection, and final snapshots.
  multi_az                     = false
  backup_retention_period      = 0
  performance_insights_enabled = false
  skip_final_snapshot          = true
  delete_automated_backups     = true
  deletion_protection          = false
  apply_immediately            = true

  tags = { Name = "${var.project_name}-postgres" }
}

# Build the connection string consumed by the ECS task in stage 2.
# It is sensitive because it embeds the generated database password.
locals {
  database_url = "postgres://${aws_db_instance.main.username}:${random_password.database.result}@${aws_db_instance.main.address}:${aws_db_instance.main.port}/${aws_db_instance.main.db_name}?uselibpqcompat=true&sslmode=require"
}
