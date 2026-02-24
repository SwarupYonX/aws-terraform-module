variable "settings" {
  description = "MSK Kafka cluster configuration."
  type = object({
    cluster_name           = string
    kafka_version          = optional(string, "3.6.0")
    number_of_broker_nodes = optional(number, 3)
    instance_type          = optional(string, "kafka.t3.small")
    subnet_ids             = list(string)
    security_group_ids     = optional(list(string), [])
    ebs_volume_size        = optional(number, 100)
    encryption_in_transit  = optional(string, "TLS")
    kms_key_arn            = optional(string, null)
    cloudwatch_log_group   = optional(string, null)
    server_properties      = optional(string, null)
    tags                   = optional(map(string), {})
  })
}
