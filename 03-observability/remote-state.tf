# Stage 3 reads resource identifiers from both earlier stages so its widgets
# can query the correct database, load balancer, ECS service, and log group.

# Network state provides the RDS instance identifier.
data "terraform_remote_state" "network" {
  backend = "local"

  config = {
    path = "${path.module}/../01-network-database/terraform.tfstate"
  }
}

# Service state provides ALB, ECS, and CloudWatch Logs identifiers.
data "terraform_remote_state" "service" {
  backend = "local"

  config = {
    path = "${path.module}/../02-application-service/terraform.tfstate"
  }
}
