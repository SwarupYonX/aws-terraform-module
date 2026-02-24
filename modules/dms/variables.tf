variable "settings" {
  description = "DMS configuration."
  type = object({
    replication_instance_id    = string
    replication_instance_class = optional(string, "dms.t3.micro")
    allocated_storage          = optional(number, 50)
    multi_az                   = optional(bool, false)
    subnet_ids                 = list(string)
    security_group_ids         = optional(list(string), [])
    endpoints = optional(list(object({
      endpoint_id   = string
      endpoint_type = string # source or target
      engine_name   = string
      server_name   = string
      port          = number
      database_name = optional(string, null)
      username      = optional(string, null)
      password      = optional(string, null)
      ssl_mode      = optional(string, "none")
    })), [])
    replication_tasks = optional(list(object({
      replication_task_id = string
      migration_type      = optional(string, "full-load-and-cdc")
      source_endpoint_id  = string
      target_endpoint_id  = string
      table_mappings      = string # JSON
      task_settings       = optional(string, null)
    })), [])
    tags = optional(map(string), {})
  })
}
