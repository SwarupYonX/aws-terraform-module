variable "settings" {
  description = "RDS Proxy configuration."
  type = object({
    name                   = string
    engine_family          = optional(string, "POSTGRESQL")
    debug_logging          = optional(bool, false)
    idle_client_timeout    = optional(number, 1800)
    require_tls            = optional(bool, true)
    role_arn               = string
    vpc_security_group_ids = list(string)
    vpc_subnet_ids         = list(string)

    auth_configs = list(object({
      auth_scheme = optional(string, "SECRETS")
      description = optional(string, "RDS Proxy auth")
      iam_auth    = optional(string, "REQUIRED")
      secret_arn  = string
    }))

    # Connection pool
    max_connections_percent      = optional(number, 100)
    max_idle_connections_percent = optional(number, 50)
    connection_borrow_timeout    = optional(number, 120)
    session_pinning_filters      = optional(list(string), [])

    # Target
    db_instance_identifier = optional(string, null)
    db_cluster_identifier  = optional(string, null)

    # Additional endpoints
    endpoints = optional(list(object({
      name                   = string
      vpc_subnet_ids         = list(string)
      vpc_security_group_ids = optional(list(string), [])
      target_role            = optional(string, "READ_ONLY")
      tags                   = optional(map(string), {})
    })), [])

    # Logging
    create_log_group   = optional(bool, false)
    log_retention_days = optional(number, 14)

    tags = optional(map(string), {})
  })
}
