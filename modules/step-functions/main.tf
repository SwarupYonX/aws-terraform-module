# --- Step Functions State Machine ---

resource "aws_sfn_state_machine" "this" {
  for_each = { for sm in var.settings.state_machines : sm.name => sm }

  name       = each.value.name
  role_arn   = each.value.role_arn != null ? each.value.role_arn : aws_iam_role.this[each.key].arn
  definition = each.value.definition
  type       = each.value.type

  dynamic "logging_configuration" {
    for_each = each.value.enable_logging ? [1] : []
    content {
      log_destination        = "${aws_cloudwatch_log_group.this[each.key].arn}:*"
      include_execution_data = each.value.include_execution_data
      level                  = each.value.log_level
    }
  }

  dynamic "tracing_configuration" {
    for_each = each.value.enable_xray ? [1] : []
    content {
      enabled = true
    }
  }

  tags = merge(var.settings.tags, each.value.tags)
}

# --- IAM Role for State Machine ---

resource "aws_iam_role" "this" {
  for_each = { for sm in var.settings.state_machines : sm.name => sm if sm.role_arn == null }

  name = "${each.value.name}-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "states.amazonaws.com" }
    }]
  })
  tags = var.settings.tags
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each = {
    for pair in flatten([
      for sm in var.settings.state_machines : [
        for arn in sm.policy_arns : {
          key        = "${sm.name}-${md5(arn)}"
          sm_name    = sm.name
          policy_arn = arn
        }
      ] if sm.role_arn == null
    ]) : pair.key => pair
  }

  role       = aws_iam_role.this[each.value.sm_name].name
  policy_arn = each.value.policy_arn
}

# --- CloudWatch Log Group ---

resource "aws_cloudwatch_log_group" "this" {
  for_each = { for sm in var.settings.state_machines : sm.name => sm if sm.enable_logging }

  name              = "/aws/states/${each.value.name}"
  retention_in_days = each.value.log_retention_days
  tags              = var.settings.tags
}
