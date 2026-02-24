variable "settings" {
  description = "EFS configuration."
  type = object({
    name             = string
    encrypted        = optional(bool, true)
    kms_key_id       = optional(string, null)
    performance_mode = optional(string, "generalPurpose")
    throughput_mode  = optional(string, "bursting")
    provisioned_throughput = optional(number, null)
    transition_to_ia = optional(string, null) # AFTER_7_DAYS, etc.
    enable_backup    = optional(bool, true)

    subnet_ids         = list(string)
    security_group_ids = optional(list(string), [])

    access_points = optional(list(object({
      name = string
      posix_user = object({
        uid = number
        gid = number
      })
      root_directory = object({
        path        = string
        owner_uid   = number
        owner_gid   = number
        permissions = optional(string, "755")
      })
    })), [])

    file_system_policy = optional(string, null)
    tags               = optional(map(string), {})
  })
}
