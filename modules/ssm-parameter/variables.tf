variable "settings" {
  description = "SSM Parameter Store configuration."
  type = object({
    parameters = list(object({
      name            = string
      description     = optional(string, "")
      type            = optional(string, "String") # String, SecureString, StringList
      value           = string
      tier            = optional(string, "Standard")
      key_id          = optional(string, null) # KMS key for SecureString
      allowed_pattern = optional(string, null)
      data_type       = optional(string, "text")
      tags            = optional(map(string), {})
    }))
    tags = optional(map(string), {})
  })
}
