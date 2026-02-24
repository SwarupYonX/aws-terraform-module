# Atlantis - Terraform CI/CD on ECS Fargate
# This is a simplified wrapper; full Atlantis deployment requires container image + config

resource "aws_ecs_cluster" "atlantis" {
  name = var.settings.name
  setting {
    name  = "containerInsights"
    value = "enabled"
  }
  tags = var.settings.tags
}

resource "aws_ecs_task_definition" "atlantis" {
  family                   = var.settings.name
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.settings.cpu
  memory                   = var.settings.memory
  execution_role_arn       = var.settings.execution_role_arn
  task_role_arn            = var.settings.task_role_arn
  container_definitions = jsonencode([{
    name      = "atlantis"
    image     = var.settings.atlantis_image
    essential = true
    portMappings = [{ containerPort = var.settings.atlantis_port, protocol = "tcp" }]
    environment = concat([
      { name = "ATLANTIS_PORT",            value = tostring(var.settings.atlantis_port) },
      { name = "ATLANTIS_REPO_ALLOWLIST",  value = var.settings.repo_allowlist },
      { name = "ATLANTIS_ATLANTIS_URL",    value = var.settings.atlantis_url },
    ], var.settings.extra_environment)
    secrets = var.settings.secrets
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = aws_cloudwatch_log_group.atlantis.name
        "awslogs-region"        = var.settings.region
        "awslogs-stream-prefix" = "atlantis"
      }
    }
  }])
  tags = var.settings.tags
}

resource "aws_ecs_service" "atlantis" {
  name            = var.settings.name
  cluster         = aws_ecs_cluster.atlantis.id
  task_definition = aws_ecs_task_definition.atlantis.arn
  desired_count   = 1
  launch_type     = "FARGATE"
  network_configuration {
    subnets          = var.settings.subnet_ids
    security_groups  = var.settings.security_group_ids
    assign_public_ip = var.settings.assign_public_ip
  }
  dynamic "load_balancer" {
    for_each = var.settings.target_group_arn != null ? [1] : []
    content {
      target_group_arn = var.settings.target_group_arn
      container_name   = "atlantis"
      container_port   = var.settings.atlantis_port
    }
  }
  tags = var.settings.tags
}

resource "aws_cloudwatch_log_group" "atlantis" {
  name              = "/ecs/${var.settings.name}"
  retention_in_days = var.settings.log_retention_days
  tags              = var.settings.tags
}
