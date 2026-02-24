variable "settings" {
  description = "RDS PostgreSQL and RDS Proxy configuration."
  type = object({
    # RDS Instance
    identifier            = string
    engine_version        = optional(string, "16.4")
    instance_class        = optional(string, "db.t4g.micro")
    allocated_storage     = optional(number, 20)
    max_allocated_storage = optional(number, 50)
    storage_type          = optional(string, "gp3")
    db_name               = string
    master_username       = string
    master_password       = string
    db_subnet_group_name  = string
    vpc_security_group_ids = list(string)
    multi_az              = optional(bool, false)
    skip_final_snapshot   = optional(bool, true)
    backup_retention_period = optional(number, 7)
    backup_window           = optional(string, "03:00-04:00")
    maintenance_window      = optional(string, "Mon:04:00-Mon:05:00")

    # RDS Proxy
    create_rds_proxy     = optional(bool, true)
    rds_proxy_name       = optional(string, null)
    rds_proxy_role_arn   = optional(string, null)
    rds_proxy_secret_arn = optional(string, null)
    vpc_subnet_ids       = optional(list(string), [])

    tags = optional(map(string), {})
  })
}
