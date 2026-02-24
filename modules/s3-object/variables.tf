variable "settings" {
  description = "S3 object upload configuration."
  type = object({
    objects = list(object({
      bucket                 = string
      key                    = string
      source                 = optional(string, null)
      content                = optional(string, null)
      content_type           = optional(string, null)
      etag                   = optional(string, null)
      acl                    = optional(string, null)
      cache_control          = optional(string, null)
      content_disposition    = optional(string, null)
      content_encoding       = optional(string, null)
      server_side_encryption = optional(string, null)
      kms_key_id             = optional(string, null)
      storage_class          = optional(string, "STANDARD")
      tags                   = optional(map(string), {})
    }))
    tags = optional(map(string), {})
  })
}
