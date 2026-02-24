# --- CloudWatch Log Groups ---

resource "aws_cloudwatch_log_group" "this" {
  for_each = { for lg in var.settings.log_groups : lg.name => lg }

  name              = each.value.name
  retention_in_days = each.value.retention_in_days

  tags = var.settings.tags
}

# --- CloudWatch Metric Alarms ---

resource "aws_cloudwatch_metric_alarm" "this" {
  for_each = { for alarm in var.settings.metric_alarms : alarm.alarm_name => alarm }

  alarm_name          = each.value.alarm_name
  alarm_description   = each.value.alarm_description
  comparison_operator = each.value.comparison_operator
  evaluation_periods  = each.value.evaluation_periods
  metric_name         = each.value.metric_name
  namespace           = each.value.namespace
  period              = each.value.period
  statistic           = each.value.statistic
  threshold           = each.value.threshold
  treat_missing_data  = each.value.treat_missing_data

  dimensions = each.value.dimensions

  alarm_actions = each.value.alarm_actions
  ok_actions    = each.value.ok_actions

  tags = var.settings.tags
}
