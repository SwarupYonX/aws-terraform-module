# --- Application / Network Load Balancer ---

resource "aws_lb" "this" {
  name               = var.settings.name
  internal           = var.settings.internal
  load_balancer_type = var.settings.load_balancer_type
  security_groups    = var.settings.security_group_ids
  subnets            = var.settings.subnet_ids

  enable_deletion_protection = var.settings.enable_deletion_protection
  enable_http2               = var.settings.enable_http2
  idle_timeout               = var.settings.idle_timeout
  drop_invalid_header_fields = var.settings.drop_invalid_header_fields

  dynamic "access_logs" {
    for_each = var.settings.access_logs != null ? [var.settings.access_logs] : []
    content {
      bucket  = access_logs.value.bucket
      prefix  = access_logs.value.prefix
      enabled = access_logs.value.enabled
    }
  }

  tags = var.settings.tags
}

# --- Target Groups ---

resource "aws_lb_target_group" "this" {
  for_each = { for tg in var.settings.target_groups : tg.name => tg }

  name        = each.value.name
  port        = each.value.port
  protocol    = each.value.protocol
  vpc_id      = each.value.vpc_id
  target_type = each.value.target_type

  deregistration_delay = each.value.deregistration_delay

  dynamic "health_check" {
    for_each = each.value.health_check != null ? [each.value.health_check] : []
    content {
      enabled             = health_check.value.enabled
      healthy_threshold   = health_check.value.healthy_threshold
      unhealthy_threshold = health_check.value.unhealthy_threshold
      timeout             = health_check.value.timeout
      interval            = health_check.value.interval
      path                = health_check.value.path
      port                = health_check.value.port
      protocol            = health_check.value.protocol
      matcher             = health_check.value.matcher
    }
  }

  dynamic "stickiness" {
    for_each = each.value.stickiness != null ? [each.value.stickiness] : []
    content {
      type            = stickiness.value.type
      cookie_duration = stickiness.value.cookie_duration
      enabled         = stickiness.value.enabled
    }
  }

  tags = merge(var.settings.tags, each.value.tags)
}

# --- Listeners ---

resource "aws_lb_listener" "this" {
  for_each = { for l in var.settings.listeners : "${l.port}-${l.protocol}" => l }

  load_balancer_arn = aws_lb.this.arn
  port              = each.value.port
  protocol          = each.value.protocol
  ssl_policy        = each.value.ssl_policy
  certificate_arn   = each.value.certificate_arn

  default_action {
    type             = each.value.default_action.type
    target_group_arn = each.value.default_action.type == "forward" ? aws_lb_target_group.this[each.value.default_action.target_group_name].arn : null

    dynamic "redirect" {
      for_each = each.value.default_action.type == "redirect" ? [each.value.default_action.redirect] : []
      content {
        port        = redirect.value.port
        protocol    = redirect.value.protocol
        status_code = redirect.value.status_code
      }
    }

    dynamic "fixed_response" {
      for_each = each.value.default_action.type == "fixed-response" ? [each.value.default_action.fixed_response] : []
      content {
        content_type = fixed_response.value.content_type
        message_body = fixed_response.value.message_body
        status_code  = fixed_response.value.status_code
      }
    }
  }

  tags = var.settings.tags
}

# --- Listener Rules ---

resource "aws_lb_listener_rule" "this" {
  for_each = { for rule in var.settings.listener_rules : rule.name => rule }

  listener_arn = aws_lb_listener.this["${each.value.listener_port}-${each.value.listener_protocol}"].arn
  priority     = each.value.priority

  action {
    type             = each.value.action.type
    target_group_arn = each.value.action.type == "forward" ? aws_lb_target_group.this[each.value.action.target_group_name].arn : null
  }

  dynamic "condition" {
    for_each = each.value.conditions
    content {
      dynamic "path_pattern" {
        for_each = condition.value.path_pattern != null ? [condition.value.path_pattern] : []
        content {
          values = path_pattern.value
        }
      }
      dynamic "host_header" {
        for_each = condition.value.host_header != null ? [condition.value.host_header] : []
        content {
          values = host_header.value
        }
      }
      dynamic "http_header" {
        for_each = condition.value.http_header != null ? [condition.value.http_header] : []
        content {
          http_header_name = http_header.value.name
          values           = http_header.value.values
        }
      }
    }
  }

  tags = var.settings.tags
}
