variable "settings" {
  description = "Auto Scaling Group configuration."
  type = object({
    name = string

    # Launch Template
    launch_template_name        = optional(string, null)
    launch_template_description = optional(string, "")
    image_id                    = string
    instance_type               = string
    key_name                    = optional(string, null)
    vpc_security_group_ids      = optional(list(string), [])
    iam_instance_profile_arn    = optional(string, null)
    user_data_base64            = optional(string, null)
    enable_monitoring           = optional(bool, true)

    block_device_mappings = optional(list(object({
      device_name           = string
      volume_size           = number
      volume_type           = optional(string, "gp3")
      encrypted             = optional(bool, true)
      kms_key_id            = optional(string, null)
      delete_on_termination = optional(bool, true)
    })), [])

    metadata_options = optional(object({
      http_endpoint               = optional(string, "enabled")
      http_tokens                 = optional(string, "required")
      http_put_response_hop_limit = optional(number, 1)
    }))

    # ASG
    min_size                  = number
    max_size                  = number
    desired_capacity          = number
    subnet_ids                = list(string)
    health_check_type         = optional(string, "EC2")
    health_check_grace_period = optional(number, 300)
    default_cooldown          = optional(number, 300)
    force_delete              = optional(bool, false)
    termination_policies      = optional(list(string), ["Default"])
    target_group_arns         = optional(list(string), [])

    enable_instance_refresh        = optional(bool, false)
    instance_refresh_min_healthy   = optional(number, 90)

    # Scaling Policies
    scaling_policies = optional(list(object({
      name               = string
      policy_type        = optional(string, "SimpleScaling")
      adjustment_type    = optional(string, "ChangeInCapacity")
      scaling_adjustment = optional(number, null)
      cooldown           = optional(number, 300)
      target_tracking = optional(object({
        target_value           = number
        predefined_metric_type = string # ASGAverageCPUUtilization, etc.
      }))
    })), [])

    # Scheduled Actions
    schedules = optional(list(object({
      name             = string
      min_size         = number
      max_size         = number
      desired_capacity = number
      recurrence       = optional(string, null)
      start_time       = optional(string, null)
      end_time         = optional(string, null)
    })), [])

    tags = optional(map(string), {})
  })
}
