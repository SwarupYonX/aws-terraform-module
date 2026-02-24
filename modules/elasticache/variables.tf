variable "settings" {
  description = "ElastiCache configuration (Redis or Memcached)."
  type = object({
    name        = string
    description = optional(string, "")
    engine      = optional(string, "redis") # redis or memcached
    engine_version = optional(string, "7.1")
    node_type      = optional(string, "cache.t4g.micro")
    port           = optional(number, 6379)

    num_cache_clusters      = optional(number, 1)
    num_node_groups         = optional(number, null)
    replicas_per_node_group = optional(number, null)

    automatic_failover_enabled = optional(bool, false)
    multi_az_enabled           = optional(bool, false)
    transit_encryption_enabled = optional(bool, true)
    auth_token                 = optional(string, null)
    kms_key_id                 = optional(string, null)

    # Networking
    create_subnet_group = optional(bool, true)
    subnet_ids          = optional(list(string), [])
    subnet_group_name   = optional(string, null)
    security_group_ids  = optional(list(string), [])

    # Parameter group
    parameter_group = optional(object({
      name   = string
      family = string
      parameters = optional(list(object({
        name  = string
        value = string
      })), [])
    }))
    parameter_group_name = optional(string, null)

    # Maintenance
    snapshot_retention_limit    = optional(number, 7)
    snapshot_window             = optional(string, "05:00-06:00")
    maintenance_window          = optional(string, "sun:06:00-sun:07:00")
    auto_minor_version_upgrade = optional(bool, true)
    apply_immediately           = optional(bool, false)

    log_delivery_configurations = optional(list(object({
      destination      = string
      destination_type = string # cloudwatch-logs or kinesis-firehose
      log_format       = string # json or text
      log_type         = string # slow-log or engine-log
    })), [])

    tags = optional(map(string), {})
  })
}
