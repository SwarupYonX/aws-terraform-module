variable "settings" {
  description = "Amazon Managed Prometheus configuration."
  type = object({
    workspace_alias            = string
    alert_manager_definition   = optional(string, null)
    rule_groups = optional(list(object({ name = string, data = string })), [])
    tags = optional(map(string), {})
  })
}
