variable "settings" {
  description = "App Runner service configuration."
  type = object({
    service_name = string
    auto_deploy  = optional(bool, false)
    image_repository = optional(object({
      image_uri = string
      type      = optional(string, "ECR")
      port      = optional(string, "8080")
    }))
    access_role_arn   = optional(string, null)
    instance_role_arn = optional(string, null)
    cpu               = optional(string, "1024")
    memory            = optional(string, "2048")
    vpc_connector_arn = optional(string, null)
    health_check = optional(object({
      protocol            = optional(string, "HTTP")
      path                = optional(string, "/")
      interval            = optional(number, 10)
      timeout             = optional(number, 5)
      healthy_threshold   = optional(number, 1)
      unhealthy_threshold = optional(number, 5)
    }))
    autoscaling = optional(object({
      max_concurrency = optional(number, 100)
      max_size        = optional(number, 10)
      min_size        = optional(number, 1)
    }))
    create_vpc_connector          = optional(bool, false)
    connector_subnet_ids          = optional(list(string), [])
    connector_security_group_ids  = optional(list(string), [])
    tags = optional(map(string), {})
  })
}
