variable "settings" {
  description = "Redshift cluster configuration."
  type = object({
    cluster_identifier = string
    database_name      = optional(string, "dev")
    master_username    = string
    master_password    = string
    node_type          = optional(string, "dc2.large")
    number_of_nodes    = optional(number, 1)
    port               = optional(number, 5439)
    publicly_accessible = optional(bool, false)
    kms_key_id       = optional(string, null)
    skip_final_snapshot = optional(bool, true)
    snapshot_retention_period = optional(number, 7)
    create_subnet_group = optional(bool, true)
    subnet_ids          = optional(list(string), [])
    subnet_group_name   = optional(string, null)
    vpc_security_group_ids = optional(list(string), [])
    parameter_group = optional(object({
      name   = string
      family = string
      parameters = optional(list(object({ name = string, value = string })), [])
    }))
    tags = optional(map(string), {})
  })
}
