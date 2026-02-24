variable "settings" {
  description = "RDS Aurora cluster configuration."
  type = object({
    cluster_identifier = string
    engine             = optional(string, "aurora-postgresql")
    engine_version     = optional(string, "16.4")
    engine_mode        = optional(string, "provisioned")
    database_name      = optional(string, null)
    master_username    = string
    master_password    = string
    port               = optional(number, 5432)

    db_subnet_group_name   = string
    vpc_security_group_ids = list(string)
    kms_key_id             = optional(string, null)

    backup_retention_period      = optional(number, 7)
    preferred_backup_window      = optional(string, "03:00-04:00")
    preferred_maintenance_window = optional(string, "Mon:04:00-Mon:05:00")
    skip_final_snapshot          = optional(bool, true)
    deletion_protection          = optional(bool, false)
    iam_auth_enabled             = optional(bool, true)

    serverless_v2 = optional(object({
      min_capacity = number
      max_capacity = number
    }))

    instances = optional(list(object({
      identifier                   = string
      instance_class               = optional(string, "db.serverless")
      monitoring_interval          = optional(number, 0)
      monitoring_role_arn          = optional(string, null)
      performance_insights_enabled = optional(bool, true)
      tags                         = optional(map(string), {})
    })), [])

    cluster_parameter_group = optional(object({
      name   = string
      family = string
      parameters = optional(list(object({
        name         = string
        value        = string
        apply_method = optional(string, "immediate")
      })), [])
    }))

    db_parameter_group = optional(object({
      name   = string
      family = string
      parameters = optional(list(object({
        name         = string
        value        = string
        apply_method = optional(string, "immediate")
      })), [])
    }))

    autoscaling = optional(object({
      min_capacity       = number
      max_capacity       = number
      target_cpu         = optional(number, 70)
      scale_in_cooldown  = optional(number, 300)
      scale_out_cooldown = optional(number, 300)
    }))

    tags = optional(map(string), {})
  })
}
