variable "settings" {
  description = "ALB/NLB configuration."
  type = object({
    name               = string
    internal           = optional(bool, false)
    load_balancer_type = optional(string, "application") # application or network
    security_group_ids = optional(list(string), [])
    subnet_ids         = list(string)

    enable_deletion_protection = optional(bool, false)
    enable_http2               = optional(bool, true)
    idle_timeout               = optional(number, 60)
    drop_invalid_header_fields = optional(bool, true)

    access_logs = optional(object({
      bucket  = string
      prefix  = optional(string, "")
      enabled = optional(bool, true)
    }))

    target_groups = optional(list(object({
      name                 = string
      port                 = number
      protocol             = optional(string, "HTTP")
      vpc_id               = string
      target_type          = optional(string, "ip") # instance, ip, lambda, alb
      deregistration_delay = optional(number, 300)
      health_check = optional(object({
        enabled             = optional(bool, true)
        healthy_threshold   = optional(number, 3)
        unhealthy_threshold = optional(number, 3)
        timeout             = optional(number, 5)
        interval            = optional(number, 30)
        path                = optional(string, "/")
        port                = optional(string, "traffic-port")
        protocol            = optional(string, "HTTP")
        matcher             = optional(string, "200")
      }))
      stickiness = optional(object({
        type            = optional(string, "lb_cookie")
        cookie_duration = optional(number, 86400)
        enabled         = optional(bool, false)
      }))
      tags = optional(map(string), {})
    })), [])

    listeners = optional(list(object({
      port            = number
      protocol        = string
      ssl_policy      = optional(string, null)
      certificate_arn = optional(string, null)
      default_action = object({
        type              = string # forward, redirect, fixed-response
        target_group_name = optional(string, null)
        redirect = optional(object({
          port        = optional(string, "443")
          protocol    = optional(string, "HTTPS")
          status_code = optional(string, "HTTP_301")
        }))
        fixed_response = optional(object({
          content_type = optional(string, "text/plain")
          message_body = optional(string, "OK")
          status_code  = optional(string, "200")
        }))
      })
    })), [])

    listener_rules = optional(list(object({
      name              = string
      listener_port     = number
      listener_protocol = string
      priority          = number
      action = object({
        type              = string
        target_group_name = optional(string, null)
      })
      conditions = list(object({
        path_pattern = optional(list(string))
        host_header  = optional(list(string))
        http_header = optional(object({
          name   = string
          values = list(string)
        }))
      }))
    })), [])

    tags = optional(map(string), {})
  })
}
