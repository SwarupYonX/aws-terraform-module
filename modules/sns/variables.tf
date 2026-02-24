variable "settings" {
  description = "SNS configuration."
  type = object({
    topics = list(object({
      name         = string
      display_name = optional(string, null)
      kms_key_id   = optional(string, null)
      fifo_topic   = optional(bool, false)
      content_based_deduplication = optional(bool, false)
      policy          = optional(string, null)
      delivery_policy = optional(string, null)
      tags            = optional(map(string), {})
    }))
    subscriptions = optional(list(object({
      topic_name           = string
      protocol             = string # email, sqs, lambda, https, etc.
      endpoint             = string
      raw_message_delivery = optional(bool, false)
      filter_policy        = optional(string, null)
      filter_policy_scope  = optional(string, null)
    })), [])
    tags = optional(map(string), {})
  })
}
