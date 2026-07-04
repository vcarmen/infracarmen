# Stage 2 public entry point. The ALB accepts HTTP requests and sends healthy
# traffic to the ECS task on container port 3000.

# The internet-facing Application Load Balancer spans both public subnets.
resource "aws_lb" "main" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [data.terraform_remote_state.network.outputs.alb_security_group_id]
  subnets            = data.terraform_remote_state.network.outputs.public_subnet_ids

  tags = { Name = "${var.project_name}-alb" }
}

# Fargate tasks use `awsvpc` networking, so the target group registers task IPs.
resource "aws_lb_target_group" "app" {
  name                 = "${var.project_name}-app"
  port                 = 3000
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = data.terraform_remote_state.network.outputs.vpc_id
  deregistration_delay = 10

  # ECS and the ALB use this endpoint to decide whether a task can receive traffic.
  health_check {
    enabled             = true
    path                = "/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = { Name = "${var.project_name}-app" }
}

# This workshop uses HTTP to avoid certificate/domain setup during the session.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
