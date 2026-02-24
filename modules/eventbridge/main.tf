# --- EventBridge Event Bus ---

resource "aws_cloudwatch_event_bus" "this" {
  for_each = { for bus in var.settings.event_buses : bus.name => bus }
  name = each.value.name
  tags = merge(var.settings.tags, each.value.tags)
}

# --- EventBridge Rules ---

resource "aws_cloudwatch_event_rule" "this" {
  for_each = { for rule in var.settings.rules : rule.name => rule }

  name           = each.value.name
  description    = each.value.description
  event_bus_name = each.value.event_bus_name != null ? each.value.event_bus_name : "default"
  event_pattern  = each.value.event_pattern
  schedule_expression = each.value.schedule_expression
  state          = each.value.state

  tags = merge(var.settings.tags, each.value.tags)
}

# --- EventBridge Targets ---

resource "aws_cloudwatch_event_target" "this" {
  for_each = { for target in var.settings.targets : "${target.rule_name}-${target.target_id}" => target }

  rule           = aws_cloudwatch_event_rule.this[each.value.rule_name].name
  event_bus_name = each.value.event_bus_name != null ? each.value.event_bus_name : "default"
  target_id      = each.value.target_id
  arn            = each.value.arn
  role_arn       = each.value.role_arn
  input          = each.value.input
  input_path     = each.value.input_path

  dynamic "input_transformer" {
    for_each = each.value.input_transformer != null ? [each.value.input_transformer] : []
    content {
      input_paths    = input_transformer.value.input_paths
      input_template = input_transformer.value.input_template
    }
  }

  dynamic "retry_policy" {
    for_each = each.value.retry_policy != null ? [each.value.retry_policy] : []
    content {
      maximum_event_age_in_seconds = retry_policy.value.maximum_event_age
      maximum_retry_attempts       = retry_policy.value.maximum_retry_attempts
    }
  }

  dynamic "dead_letter_config" {
    for_each = each.value.dead_letter_arn != null ? [1] : []
    content {
      arn = each.value.dead_letter_arn
    }
  }
}

# --- EventBridge Archive ---

resource "aws_cloudwatch_event_archive" "this" {
  for_each = { for archive in var.settings.archives : archive.name => archive }

  name             = each.value.name
  event_source_arn = each.value.event_source_arn
  retention_days   = each.value.retention_days
  event_pattern    = each.value.event_pattern
}
