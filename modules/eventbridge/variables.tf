variable "settings" {
  description = "EventBridge configuration."
  type = object({
    event_buses = optional(list(object({
      name = string
      tags = optional(map(string), {})
    })), [])

    rules = optional(list(object({
      name                = string
      description         = optional(string, "")
      event_bus_name      = optional(string, null)
      event_pattern       = optional(string, null)
      schedule_expression = optional(string, null)
      state               = optional(string, "ENABLED")
      tags                = optional(map(string), {})
    })), [])

    targets = optional(list(object({
      rule_name      = string
      event_bus_name = optional(string, null)
      target_id      = string
      arn            = string
      role_arn       = optional(string, null)
      input          = optional(string, null)
      input_path     = optional(string, null)
      input_transformer = optional(object({
        input_paths    = map(string)
        input_template = string
      }))
      retry_policy = optional(object({
        maximum_event_age      = optional(number, 86400)
        maximum_retry_attempts = optional(number, 185)
      }))
      dead_letter_arn = optional(string, null)
    })), [])

    archives = optional(list(object({
      name             = string
      event_source_arn = string
      retention_days   = optional(number, 0)
      event_pattern    = optional(string, null)
    })), [])

    tags = optional(map(string), {})
  })
}
