# --- Classic Elastic Load Balancer ---

resource "aws_elb" "this" {
  name            = var.settings.name
  subnets         = var.settings.subnet_ids
  security_groups = var.settings.security_group_ids
  internal        = var.settings.internal

  cross_zone_load_balancing   = var.settings.cross_zone_load_balancing
  idle_timeout                = var.settings.idle_timeout
  connection_draining         = var.settings.connection_draining
  connection_draining_timeout = var.settings.connection_draining_timeout

  dynamic "listener" {
    for_each = var.settings.listeners
    content {
      instance_port      = listener.value.instance_port
      instance_protocol  = listener.value.instance_protocol
      lb_port            = listener.value.lb_port
      lb_protocol        = listener.value.lb_protocol
      ssl_certificate_id = lookup(listener.value, "ssl_certificate_id", null)
    }
  }

  dynamic "health_check" {
    for_each = var.settings.health_check != null ? [var.settings.health_check] : []
    content {
      target              = health_check.value.target
      interval            = health_check.value.interval
      timeout             = health_check.value.timeout
      healthy_threshold   = health_check.value.healthy_threshold
      unhealthy_threshold = health_check.value.unhealthy_threshold
    }
  }

  tags = var.settings.tags
}
