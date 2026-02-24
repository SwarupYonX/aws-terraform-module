variable "settings" {
  description = "KMS key configuration."
  type = object({
    keys = list(object({
      alias                   = string
      description             = optional(string, "")
      deletion_window_in_days = optional(number, 30)
      enable_key_rotation     = optional(bool, true)
      rotation_period_in_days = optional(number, 365)
      key_usage               = optional(string, "ENCRYPT_DECRYPT")
      key_spec                = optional(string, "SYMMETRIC_DEFAULT")
      multi_region            = optional(bool, false)
      policy                  = optional(string, null)
      grants = optional(list(object({
        name              = string
        grantee_principal = string
        operations        = list(string)
      })), [])
      tags = optional(map(string), {})
    }))
    tags = optional(map(string), {})
  })
}
