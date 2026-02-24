variable "settings" {
  description = "AppConfig configuration."
  type = object({
    application_name = string
    description      = optional(string, "")
    environments = optional(list(object({
      name        = string
      description = optional(string, "")
      tags        = optional(map(string), {})
    })), [])
    configuration_profiles = optional(list(object({
      name         = string
      location_uri = optional(string, "hosted")
      type         = optional(string, "AWS.Freeform")
      content      = optional(string, null)
      content_type = optional(string, "application/json")
    })), [])
    tags = optional(map(string), {})
  })
}
