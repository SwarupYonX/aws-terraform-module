variable "settings" {
  description = "ECR repository configuration."
  type = object({
    repositories = list(object({
      name                 = string
      image_tag_mutability = optional(string, "MUTABLE")
      scan_on_push         = optional(bool, true)
      force_delete         = optional(bool, false)
      kms_key_id           = optional(string, null)
      lifecycle_policy     = optional(string, null) # JSON
      repository_policy    = optional(string, null) # JSON
      tags                 = optional(map(string), {})
    }))
    tags = optional(map(string), {})
  })
}
