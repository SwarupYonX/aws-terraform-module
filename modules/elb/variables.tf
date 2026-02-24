variable "settings" {
  description = "Classic ELB configuration."
  type = object({
    name               = string
    subnet_ids         = list(string)
    security_group_ids = optional(list(string), [])
    internal           = optional(bool, false)

    cross_zone_load_balancing   = optional(bool, true)
    idle_timeout                = optional(number, 60)
    connection_draining         = optional(bool, true)
    connection_draining_timeout = optional(number, 300)

    listeners = list(object({
      instance_port      = number
      instance_protocol  = string
      lb_port            = number
      lb_protocol        = string
      ssl_certificate_id = optional(string, null)
    }))

    health_check = optional(object({
      target              = string
      interval            = optional(number, 30)
      timeout             = optional(number, 5)
      healthy_threshold   = optional(number, 2)
      unhealthy_threshold = optional(number, 2)
    }))

    tags = optional(map(string), {})
  })
}
