variable "settings" {
  description = "FSx file system configuration."
  type = object({
    lustre_file_systems = optional(list(object({
      name                       = string
      subnet_ids                 = list(string)
      storage_capacity           = number
      deployment_type            = optional(string, "SCRATCH_2")
      storage_type               = optional(string, "SSD")
      per_unit_storage_throughput = optional(number, null)
      security_group_ids         = optional(list(string), [])
      kms_key_id                 = optional(string, null)
      auto_import_policy         = optional(string, null)
      import_path                = optional(string, null)
      export_path                = optional(string, null)
    })), [])

    ontap_file_systems = optional(list(object({
      name                  = string
      subnet_ids            = list(string)
      preferred_subnet_id   = string
      storage_capacity      = number
      deployment_type       = optional(string, "MULTI_AZ_1")
      throughput_capacity   = number
      security_group_ids    = optional(list(string), [])
      kms_key_id            = optional(string, null)
      backup_retention_days = optional(number, 7)
    })), [])

    openzfs_file_systems = optional(list(object({
      name                = string
      subnet_ids          = list(string)
      storage_capacity    = number
      deployment_type     = optional(string, "SINGLE_AZ_1")
      throughput_capacity = number
      security_group_ids  = optional(list(string), [])
      kms_key_id          = optional(string, null)
    })), [])

    windows_file_systems = optional(list(object({
      name                  = string
      subnet_ids            = list(string)
      storage_capacity      = number
      throughput_capacity    = number
      security_group_ids    = optional(list(string), [])
      kms_key_id            = optional(string, null)
      active_directory_id   = string
      deployment_type       = optional(string, "SINGLE_AZ_1")
      preferred_subnet_id   = optional(string, null)
      backup_retention_days = optional(number, 7)
    })), [])

    tags = optional(map(string), {})
  })
}
