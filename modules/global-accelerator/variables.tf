variable "settings" {
  description = "Global Accelerator configuration."
  type = object({
    name            = string
    ip_address_type = optional(string, "IPV4")
    enabled         = optional(bool, true)
    listeners = optional(list(object({
      from_port = number
      to_port   = number
      protocol  = optional(string, "TCP")
    })), [])
    endpoint_groups = optional(list(object({
      name                  = string
      listener_from_port    = number
      listener_to_port      = number
      region                = string
      health_check_port     = optional(number, null)
      health_check_protocol = optional(string, "TCP")
      health_check_path     = optional(string, null)
      health_check_interval = optional(number, 30)
      threshold_count       = optional(number, 3)
      traffic_dial_percentage = optional(number, 100)
      endpoints = optional(list(object({ endpoint_id = string, weight = optional(number, 100) })), [])
    })), [])
    tags = optional(map(string), {})
  })
}
