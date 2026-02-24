variable "settings" {
  description = "Step Functions configuration."
  type = object({
    state_machines = list(object({
      name       = string
      definition = string # JSON ASL definition
      role_arn   = optional(string, null)
      type       = optional(string, "STANDARD") # STANDARD or EXPRESS
      policy_arns = optional(list(string), [])

      enable_logging         = optional(bool, true)
      log_level              = optional(string, "ERROR")
      include_execution_data = optional(bool, false)
      log_retention_days     = optional(number, 14)

      enable_xray = optional(bool, false)
      tags        = optional(map(string), {})
    }))
    tags = optional(map(string), {})
  })
}
