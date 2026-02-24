variable "settings" {
  description = "CloudWatch configuration."
  type = object({
    log_groups = optional(list(object({
      name              = string
      retention_in_days = optional(number, 14)
    })), [])

    metric_alarms = optional(list(object({
      alarm_name          = string
      alarm_description   = optional(string, "")
      comparison_operator = string
      evaluation_periods  = number
      metric_name         = string
      namespace           = string
      period              = number
      statistic           = string
      threshold           = number
      treat_missing_data  = optional(string, "notBreaching")
      dimensions          = optional(map(string), {})
      alarm_actions       = optional(list(string), [])
      ok_actions          = optional(list(string), [])
    })), [])

    tags = optional(map(string), {})
  })
}
