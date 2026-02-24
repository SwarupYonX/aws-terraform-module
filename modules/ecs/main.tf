# --- ECS Cluster ---

resource "aws_ecs_cluster" "this" {
  name = var.settings.cluster_name

  dynamic "setting" {
    for_each = var.settings.container_insights ? [1] : []
    content {
      name  = "containerInsights"
      value = "enabled"
    }
  }

  dynamic "configuration" {
    for_each = var.settings.execute_command_logging != null ? [1] : []
    content {
      execute_command_configuration {
        logging = var.settings.execute_command_logging
        dynamic "log_configuration" {
          for_each = var.settings.execute_command_log_group != null ? [1] : []
          content {
            cloud_watch_log_group_name = var.settings.execute_command_log_group
          }
        }
      }
    }
  }

  tags = var.settings.tags
}

resource "aws_ecs_cluster_capacity_providers" "this" {
  count = length(var.settings.capacity_providers) > 0 ? 1 : 0

  cluster_name       = aws_ecs_cluster.this.name
  capacity_providers = var.settings.capacity_providers

  dynamic "default_capacity_provider_strategy" {
    for_each = var.settings.default_capacity_provider_strategy
    content {
      capacity_provider = default_capacity_provider_strategy.value.capacity_provider
      weight            = default_capacity_provider_strategy.value.weight
      base              = default_capacity_provider_strategy.value.base
    }
  }
}

# --- ECS Task Definition ---

resource "aws_ecs_task_definition" "this" {
  for_each = { for svc in var.settings.services : svc.name => svc }

  family                   = each.value.task_family
  requires_compatibilities = each.value.launch_type == "FARGATE" ? ["FARGATE"] : ["EC2"]
  network_mode             = each.value.network_mode
  cpu                      = each.value.cpu
  memory                   = each.value.memory
  execution_role_arn       = each.value.execution_role_arn
  task_role_arn            = each.value.task_role_arn

  container_definitions = jsonencode(each.value.container_definitions)

  dynamic "runtime_platform" {
    for_each = each.value.runtime_platform != null ? [each.value.runtime_platform] : []
    content {
      operating_system_family = runtime_platform.value.operating_system_family
      cpu_architecture        = runtime_platform.value.cpu_architecture
    }
  }

  tags = merge(var.settings.tags, each.value.tags)
}

# --- ECS Service ---

resource "aws_ecs_service" "this" {
  for_each = { for svc in var.settings.services : svc.name => svc }

  name            = each.value.name
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.this[each.key].arn
  desired_count   = each.value.desired_count
  launch_type     = each.value.launch_type

  force_new_deployment   = each.value.force_new_deployment
  enable_execute_command = each.value.enable_execute_command

  dynamic "network_configuration" {
    for_each = each.value.network_mode == "awsvpc" ? [1] : []
    content {
      subnets          = each.value.subnet_ids
      security_groups  = each.value.security_group_ids
      assign_public_ip = each.value.assign_public_ip
    }
  }

  dynamic "load_balancer" {
    for_each = each.value.load_balancer != null ? [each.value.load_balancer] : []
    content {
      target_group_arn = load_balancer.value.target_group_arn
      container_name   = load_balancer.value.container_name
      container_port   = load_balancer.value.container_port
    }
  }

  dynamic "service_registries" {
    for_each = each.value.service_registry_arn != null ? [1] : []
    content {
      registry_arn = each.value.service_registry_arn
    }
  }

  deployment_circuit_breaker {
    enable   = each.value.enable_circuit_breaker
    rollback = each.value.enable_circuit_breaker
  }

  tags = merge(var.settings.tags, each.value.tags)

  depends_on = [aws_ecs_task_definition.this]
}

# --- ECS Service Auto Scaling ---

resource "aws_appautoscaling_target" "ecs" {
  for_each = {
    for svc in var.settings.services : svc.name => svc
    if svc.autoscaling != null
  }

  max_capacity       = each.value.autoscaling.max_capacity
  min_capacity       = each.value.autoscaling.min_capacity
  resource_id        = "service/${aws_ecs_cluster.this.name}/${aws_ecs_service.this[each.key].name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "ecs_cpu" {
  for_each = {
    for svc in var.settings.services : svc.name => svc
    if svc.autoscaling != null && svc.autoscaling.cpu_target != null
  }

  name               = "${each.value.name}-cpu-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.ecs[each.key].scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs[each.key].service_namespace

  target_tracking_scaling_policy_configuration {
    target_value = each.value.autoscaling.cpu_target

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
  }
}

resource "aws_appautoscaling_policy" "ecs_memory" {
  for_each = {
    for svc in var.settings.services : svc.name => svc
    if svc.autoscaling != null && svc.autoscaling.memory_target != null
  }

  name               = "${each.value.name}-memory-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.ecs[each.key].scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs[each.key].service_namespace

  target_tracking_scaling_policy_configuration {
    target_value = each.value.autoscaling.memory_target

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageMemoryUtilization"
    }
  }
}
