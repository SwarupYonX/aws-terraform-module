variable "settings" {
  description = "OpenSearch domain configuration."
  type = object({
    domain_name    = string
    engine_version = optional(string, "OpenSearch_2.13")

    instance_type            = optional(string, "t3.small.search")
    instance_count           = optional(number, 1)
    dedicated_master_enabled = optional(bool, false)
    dedicated_master_type    = optional(string, null)
    dedicated_master_count   = optional(number, null)
    zone_awareness_enabled   = optional(bool, false)
    availability_zone_count  = optional(number, 2)
    warm_enabled             = optional(bool, false)
    warm_type                = optional(string, null)
    warm_count               = optional(number, null)

    ebs_volume_type = optional(string, "gp3")
    ebs_volume_size = optional(number, 20)
    ebs_iops        = optional(number, null)
    ebs_throughput  = optional(number, null)
    kms_key_id      = optional(string, null)

    subnet_ids         = optional(list(string), [])
    security_group_ids = optional(list(string), [])

    tls_security_policy           = optional(string, "Policy-Min-TLS-1-2-2019-07")
    advanced_security_enabled     = optional(bool, false)
    internal_user_database_enabled = optional(bool, false)
    master_user_name               = optional(string, null)
    master_user_password           = optional(string, null)

    auto_tune_enabled = optional(bool, false)
    access_policies   = optional(string, null)
    log_types         = optional(list(string), []) # INDEX_SLOW_LOGS, SEARCH_SLOW_LOGS, ES_APPLICATION_LOGS
    log_retention_days = optional(number, 14)

    tags = optional(map(string), {})
  })
}
