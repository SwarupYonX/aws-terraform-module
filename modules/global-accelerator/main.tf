resource "aws_globalaccelerator_accelerator" "this" {
  name            = var.settings.name
  ip_address_type = var.settings.ip_address_type
  enabled         = var.settings.enabled
  tags            = var.settings.tags
}
resource "aws_globalaccelerator_listener" "this" {
  for_each        = { for l in var.settings.listeners : "${l.from_port}-${l.to_port}" => l }
  accelerator_arn = aws_globalaccelerator_accelerator.this.id
  protocol        = each.value.protocol
  port_range {
    from_port = each.value.from_port
    to_port   = each.value.to_port
  }
}
resource "aws_globalaccelerator_endpoint_group" "this" {
  for_each                        = { for eg in var.settings.endpoint_groups : eg.name => eg }
  listener_arn                    = aws_globalaccelerator_listener.this["${each.value.listener_from_port}-${each.value.listener_to_port}"].id
  endpoint_group_region           = each.value.region
  health_check_port               = each.value.health_check_port
  health_check_protocol           = each.value.health_check_protocol
  health_check_path               = each.value.health_check_path
  health_check_interval_seconds   = each.value.health_check_interval
  threshold_count                 = each.value.threshold_count
  traffic_dial_percentage         = each.value.traffic_dial_percentage
  dynamic "endpoint_configuration" {
    for_each = each.value.endpoints
    content {
      endpoint_id = endpoint_configuration.value.endpoint_id
      weight      = endpoint_configuration.value.weight
    }
  }
}
