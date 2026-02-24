variable "settings" {
  description = "MemoryDB configuration."
  type = object({
    name                      = string
    node_type                 = optional(string, "db.t4g.small")
    num_shards                = optional(number, 1)
    num_replicas_per_shard    = optional(number, 1)
    engine_version            = optional(string, "7.1")
    port                      = optional(number, 6379)
    tls_enabled               = optional(bool, true)
    kms_key_arn               = optional(string, null)

    create_subnet_group = optional(bool, true)
    subnet_ids          = optional(list(string), [])
    subnet_group_name   = optional(string, null)
    security_group_ids  = optional(list(string), [])

    create_parameter_group = optional(bool, false)
    parameter_group_family = optional(string, "memorydb_redis7")
    parameter_group_name   = optional(string, null)
    parameters = optional(list(object({
      name  = string
      value = string
    })), [])

    create_acl = optional(bool, true)
    acl_name   = optional(string, null)
    users = optional(list(object({
      user_name     = string
      access_string = optional(string, "on ~* &* +@all")
      auth_type     = optional(string, "password")
      passwords     = optional(list(string), [])
    })), [])

    snapshot_retention_limit    = optional(number, 7)
    snapshot_window             = optional(string, "05:00-06:00")
    maintenance_window          = optional(string, "sun:06:00-sun:07:00")
    auto_minor_version_upgrade = optional(bool, true)

    tags = optional(map(string), {})
  })
}
