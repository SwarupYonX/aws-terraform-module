variable "settings" {
  description = "SQS queue configuration."
  type = object({
    queues = list(object({
      name                        = string
      visibility_timeout          = optional(number, 30)
      message_retention           = optional(number, 345600) # 4 days
      max_message_size            = optional(number, 262144) # 256KB
      delay_seconds               = optional(number, 0)
      receive_wait_time           = optional(number, 0)
      fifo_queue                  = optional(bool, false)
      content_based_deduplication = optional(bool, false)
      kms_key_id                  = optional(string, null)
      policy                      = optional(string, null)

      create_dlq            = optional(bool, true)
      max_receive_count     = optional(number, 5)
      dlq_message_retention = optional(number, 1209600) # 14 days
      redrive_policy        = optional(string, null)

      tags = optional(map(string), {})
    }))
    tags = optional(map(string), {})
  })
}
