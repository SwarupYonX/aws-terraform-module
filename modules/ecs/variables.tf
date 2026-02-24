variable "settings" {
  description = "ECS cluster and service configuration."
  type = object({
    cluster_name       = string
    container_insights = optional(bool, true)
    execute_command_logging  = optional(string, null) # OVERRIDE, DEFAULT, NONE
    execute_command_log_group = optional(string, null)

    capacity_providers = optional(list(string), ["FARGATE", "FARGATE_SPOT"])
    default_capacity_provider_strategy = optional(list(object({
      capacity_provider = string
      weight            = optional(number, 1)
      base              = optional(number, 0)
    })), [])

    services = optional(list(object({
      name        = string
      task_family = string
      launch_type = optional(string, "FARGATE")

      # Task Definition
      network_mode       = optional(string, "awsvpc")
      cpu                = optional(string, "256")
      memory             = optional(string, "512")
      execution_role_arn = string
      task_role_arn      = optional(string, null)

      container_definitions = list(object({
        name         = string
        image        = string
        cpu          = optional(number, 0)
        memory       = optional(number, null)
        essential    = optional(bool, true)
        portMappings = optional(list(object({
          containerPort = number
          protocol      = optional(string, "tcp")
          hostPort      = optional(number, null)
        })), [])
        environment = optional(list(object({
          name  = string
          value = string
        })), [])
        secrets = optional(list(object({
          name      = string
          valueFrom = string
        })), [])
        logConfiguration = optional(object({
          logDriver = optional(string, "awslogs")
          options   = map(string)
        }))
        healthCheck = optional(object({
          command     = list(string)
          interval    = optional(number, 30)
          timeout     = optional(number, 5)
          retries     = optional(number, 3)
          startPeriod = optional(number, 0)
        }))
      }))

      runtime_platform = optional(object({
        operating_system_family = optional(string, "LINUX")
        cpu_architecture        = optional(string, "X86_64")
      }))

      # Service
      desired_count          = optional(number, 1)
      force_new_deployment   = optional(bool, true)
      enable_execute_command = optional(bool, false)
      enable_circuit_breaker = optional(bool, true)
      subnet_ids             = optional(list(string), [])
      security_group_ids     = optional(list(string), [])
      assign_public_ip       = optional(bool, false)

      load_balancer = optional(object({
        target_group_arn = string
        container_name   = string
        container_port   = number
      }))

      service_registry_arn = optional(string, null)

      # Auto Scaling
      autoscaling = optional(object({
        min_capacity  = number
        max_capacity  = number
        cpu_target    = optional(number, null)
        memory_target = optional(number, null)
      }))

      tags = optional(map(string), {})
    })), [])

    tags = optional(map(string), {})
  })
}
