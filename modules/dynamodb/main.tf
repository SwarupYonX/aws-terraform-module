# --- DynamoDB Table ---

resource "aws_dynamodb_table" "this" {
  for_each = { for tbl in var.settings.tables : tbl.name => tbl }

  name         = each.value.name
  billing_mode = each.value.billing_mode
  hash_key     = each.value.hash_key
  range_key    = each.value.range_key

  read_capacity  = each.value.billing_mode == "PROVISIONED" ? each.value.read_capacity : null
  write_capacity = each.value.billing_mode == "PROVISIONED" ? each.value.write_capacity : null

  table_class          = each.value.table_class
  deletion_protection_enabled = each.value.deletion_protection

  dynamic "attribute" {
    for_each = each.value.attributes
    content {
      name = attribute.value.name
      type = attribute.value.type
    }
  }

  dynamic "global_secondary_index" {
    for_each = each.value.global_secondary_indexes
    content {
      name               = global_secondary_index.value.name
      hash_key           = global_secondary_index.value.hash_key
      range_key          = global_secondary_index.value.range_key
      projection_type    = global_secondary_index.value.projection_type
      non_key_attributes = global_secondary_index.value.non_key_attributes
      read_capacity      = global_secondary_index.value.read_capacity
      write_capacity     = global_secondary_index.value.write_capacity
    }
  }

  dynamic "local_secondary_index" {
    for_each = each.value.local_secondary_indexes
    content {
      name               = local_secondary_index.value.name
      range_key          = local_secondary_index.value.range_key
      projection_type    = local_secondary_index.value.projection_type
      non_key_attributes = local_secondary_index.value.non_key_attributes
    }
  }

  dynamic "ttl" {
    for_each = each.value.ttl_attribute != null ? [1] : []
    content {
      attribute_name = each.value.ttl_attribute
      enabled        = true
    }
  }

  point_in_time_recovery {
    enabled = each.value.point_in_time_recovery
  }

  dynamic "server_side_encryption" {
    for_each = each.value.kms_key_arn != null ? [1] : []
    content {
      enabled     = true
      kms_key_arn = each.value.kms_key_arn
    }
  }

  dynamic "replica" {
    for_each = each.value.replica_regions
    content {
      region_name = replica.value
    }
  }

  stream_enabled   = each.value.stream_enabled
  stream_view_type = each.value.stream_enabled ? each.value.stream_view_type : null

  tags = merge(var.settings.tags, each.value.tags)
}

# --- Auto Scaling ---

resource "aws_appautoscaling_target" "read" {
  for_each = {
    for tbl in var.settings.tables : tbl.name => tbl
    if tbl.autoscaling != null && tbl.billing_mode == "PROVISIONED"
  }

  max_capacity       = each.value.autoscaling.read_max_capacity
  min_capacity       = each.value.autoscaling.read_min_capacity
  resource_id        = "table/${aws_dynamodb_table.this[each.key].name}"
  scalable_dimension = "dynamodb:table:ReadCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "read" {
  for_each = {
    for tbl in var.settings.tables : tbl.name => tbl
    if tbl.autoscaling != null && tbl.billing_mode == "PROVISIONED"
  }

  name               = "${each.value.name}-read-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.read[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.read[each.key].scalable_dimension
  service_namespace  = aws_appautoscaling_target.read[each.key].service_namespace

  target_tracking_scaling_policy_configuration {
    target_value = each.value.autoscaling.read_target_utilization
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBReadCapacityUtilization"
    }
  }
}

resource "aws_appautoscaling_target" "write" {
  for_each = {
    for tbl in var.settings.tables : tbl.name => tbl
    if tbl.autoscaling != null && tbl.billing_mode == "PROVISIONED"
  }

  max_capacity       = each.value.autoscaling.write_max_capacity
  min_capacity       = each.value.autoscaling.write_min_capacity
  resource_id        = "table/${aws_dynamodb_table.this[each.key].name}"
  scalable_dimension = "dynamodb:table:WriteCapacityUnits"
  service_namespace  = "dynamodb"
}

resource "aws_appautoscaling_policy" "write" {
  for_each = {
    for tbl in var.settings.tables : tbl.name => tbl
    if tbl.autoscaling != null && tbl.billing_mode == "PROVISIONED"
  }

  name               = "${each.value.name}-write-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.write[each.key].resource_id
  scalable_dimension = aws_appautoscaling_target.write[each.key].scalable_dimension
  service_namespace  = aws_appautoscaling_target.write[each.key].service_namespace

  target_tracking_scaling_policy_configuration {
    target_value = each.value.autoscaling.write_target_utilization
    predefined_metric_specification {
      predefined_metric_type = "DynamoDBWriteCapacityUtilization"
    }
  }
}
