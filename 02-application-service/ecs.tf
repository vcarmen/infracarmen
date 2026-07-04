# Stage 2 application runtime. ECS keeps the requested Fargate tasks running
# behind the ALB and sends application and performance logs to CloudWatch.

# Create the performance log group before enabling enhanced Container Insights.
# One-day retention limits workshop cost and lets Terraform remove it at cleanup.
resource "aws_cloudwatch_log_group" "container_insights" {
  name              = "/aws/ecs/containerinsights/${var.project_name}-cluster/performance"
  retention_in_days = 1
}

# The cluster groups the workshop's ECS service and tasks.
resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-cluster"

  setting {
    name  = "containerInsights"
    value = "enhanced"
  }

  tags = { Name = "${var.project_name}-cluster" }

  depends_on = [aws_cloudwatch_log_group.container_insights]
}

# Keep application logs for one day to limit cost after the workshop.
resource "aws_cloudwatch_log_group" "app" {
  name              = "/aws/ecs/${var.project_name}"
  retention_in_days = 1
}

# The task definition is the versioned blueprint for each application task.
resource "aws_ecs_task_definition" "app" {
  family                   = var.project_name
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.execution.arn

  # Match the operating system and architecture of the prepared container image.
  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  # ECS expects container definitions as JSON; jsonencode keeps them in HCL.
  container_definitions = jsonencode([{
    name      = "muyu"
    image     = var.image_uri
    essential = true
    portMappings = [{
      containerPort = 3000
      hostPort      = 3000
      protocol      = "tcp"
    }]
    # Workshop simplification: inject the database URL directly from local state.
    # Production services should retrieve credentials from a secrets service.
    environment = [{
      name  = "DATABASE_URL"
      value = sensitive(data.terraform_remote_state.network.outputs.database_url)
    }]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.app.name
        awslogs-region        = "us-east-1"
        awslogs-stream-prefix = "app"
      }
    }
  }])
}

# The service maintains the desired task count and replaces unhealthy deployments.
resource "aws_ecs_service" "app" {
  name            = "${var.project_name}-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  health_check_grace_period_seconds = 30
  wait_for_steady_state             = true

  # Roll back automatically when a new task cannot become healthy.
  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  # Public IPs provide image-pull egress without adding a NAT gateway to the lab.
  network_configuration {
    subnets          = data.terraform_remote_state.network.outputs.public_subnet_ids
    security_groups  = [data.terraform_remote_state.network.outputs.app_security_group_id]
    assign_public_ip = true
  }

  # Register each task IP in the ALB target group defined in `alb.tf`.
  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = "muyu"
    container_port   = 3000
  }

  # These dependencies have no direct attribute reference but must exist first.
  depends_on = [
    aws_iam_role_policy_attachment.execution,
    aws_lb_listener.http,
  ]
}
