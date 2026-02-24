variable "settings" {
  description = "Secrets Manager configuration."
  type = object({
    secrets = list(object({
      name          = string
      description   = optional(string, "")
      secret_string = optional(string, null)
    }))
    recovery_window_in_days = optional(number, 7)
    tags                    = optional(map(string), {})
  })
}
