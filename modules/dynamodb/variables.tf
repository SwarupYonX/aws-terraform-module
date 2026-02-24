variable "settings" {
  description = "DynamoDB table configuration."
  type = object({
    tables = list(object({
      name           = string
      billing_mode   = optional(string, "PAY_PER_REQUEST")
      hash_key       = string
      range_key      = optional(string, null)
      read_capacity  = optional(number, null)
      write_capacity = optional(number, null)
      table_class    = optional(string, "STANDARD")
      deletion_protection = optional(bool, false)

      attributes = list(object({
        name = string
        type = string # S, N, B
      }))

      global_secondary_indexes = optional(list(object({
        name               = string
        hash_key           = string
        range_key          = optional(string, null)
        projection_type    = optional(string, "ALL")
        non_key_attributes = optional(list(string), null)
        read_capacity      = optional(number, null)
        write_capacity     = optional(number, null)
      })), [])

      local_secondary_indexes = optional(list(object({
        name               = string
        range_key          = string
        projection_type    = optional(string, "ALL")
        non_key_attributes = optional(list(string), null)
      })), [])

      ttl_attribute          = optional(string, null)
      point_in_time_recovery = optional(bool, true)
      kms_key_arn            = optional(string, null)
      stream_enabled         = optional(bool, false)
      stream_view_type       = optional(string, "NEW_AND_OLD_IMAGES")
      replica_regions        = optional(list(string), [])

      autoscaling = optional(object({
        read_min_capacity        = number
        read_max_capacity        = number
        read_target_utilization  = optional(number, 70)
        write_min_capacity       = number
        write_max_capacity       = number
        write_target_utilization = optional(number, 70)
      }))

      tags = optional(map(string), {})
    }))
    tags = optional(map(string), {})
  })
}
