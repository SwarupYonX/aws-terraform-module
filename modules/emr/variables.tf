variable "settings" {
  description = "EMR cluster configuration."
  type = object({
    name                 = string
    release_label        = optional(string, "emr-7.0.0")
    applications         = optional(list(string), ["Spark"])
    service_role         = string
    instance_profile     = string
    log_uri              = optional(string, null)
    subnet_id            = string
    master_security_group = optional(string, null)
    slave_security_group  = optional(string, null)
    key_name              = optional(string, null)
    master_instance_type  = optional(string, "m5.xlarge")
    core_instance_type    = optional(string, "m5.xlarge")
    core_instance_count   = optional(number, 2)
    idle_timeout          = optional(number, null)
    tags                  = optional(map(string), {})
  })
}
