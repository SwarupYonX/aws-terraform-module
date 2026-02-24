# --- Aurora Cluster ---

resource "aws_rds_cluster" "this" {
  cluster_identifier     = var.settings.cluster_identifier
  engine                 = var.settings.engine
  engine_version         = var.settings.engine_version
  engine_mode            = var.settings.engine_mode
  database_name          = var.settings.database_name
  master_username        = var.settings.master_username
  master_password        = var.settings.master_password
  port                   = var.settings.port

  db_subnet_group_name   = var.settings.db_subnet_group_name
  vpc_security_group_ids = var.settings.vpc_security_group_ids

  storage_encrypted = true
  kms_key_id        = var.settings.kms_key_id

  backup_retention_period = var.settings.backup_retention_period
  preferred_backup_window = var.settings.preferred_backup_window
  preferred_maintenance_window = var.settings.preferred_maintenance_window

  skip_final_snapshot       = var.settings.skip_final_snapshot
  final_snapshot_identifier = var.settings.skip_final_snapshot ? null : "${var.settings.cluster_identifier}-final"
  copy_tags_to_snapshot     = true
  deletion_protection       = var.settings.deletion_protection

  iam_database_authentication_enabled = var.settings.iam_auth_enabled

  dynamic "serverlessv2_scaling_configuration" {
    for_each = var.settings.serverless_v2 != null ? [var.settings.serverless_v2] : []
    content {
      min_capacity = serverlessv2_scaling_configuration.value.min_capacity
      max_capacity = serverlessv2_scaling_configuration.value.max_capacity
    }
  }

  tags = var.settings.tags
}

# --- Aurora Cluster Instances ---

resource "aws_rds_cluster_instance" "this" {
  for_each = { for inst in var.settings.instances : inst.identifier => inst }

  identifier           = each.value.identifier
  cluster_identifier   = aws_rds_cluster.this.id
  instance_class       = each.value.instance_class
  engine               = aws_rds_cluster.this.engine
  engine_version       = aws_rds_cluster.this.engine_version
  publicly_accessible  = false
  db_subnet_group_name = var.settings.db_subnet_group_name

  monitoring_interval = each.value.monitoring_interval
  monitoring_role_arn = each.value.monitoring_role_arn

  performance_insights_enabled = each.value.performance_insights_enabled

  tags = merge(var.settings.tags, each.value.tags)
}

# --- Cluster Parameter Group ---

resource "aws_rds_cluster_parameter_group" "this" {
  count = var.settings.cluster_parameter_group != null ? 1 : 0

  name   = var.settings.cluster_parameter_group.name
  family = var.settings.cluster_parameter_group.family

  dynamic "parameter" {
    for_each = var.settings.cluster_parameter_group.parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = var.settings.tags
}

# --- DB Parameter Group ---

resource "aws_db_parameter_group" "this" {
  count = var.settings.db_parameter_group != null ? 1 : 0

  name   = var.settings.db_parameter_group.name
  family = var.settings.db_parameter_group.family

  dynamic "parameter" {
    for_each = var.settings.db_parameter_group.parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = var.settings.tags
}

# --- Auto Scaling ---

resource "aws_appautoscaling_target" "this" {
  count = var.settings.autoscaling != null ? 1 : 0

  max_capacity       = var.settings.autoscaling.max_capacity
  min_capacity       = var.settings.autoscaling.min_capacity
  resource_id        = "cluster:${aws_rds_cluster.this.id}"
  scalable_dimension = "rds:cluster:ReadReplicaCount"
  service_namespace  = "rds"
}

resource "aws_appautoscaling_policy" "this" {
  count = var.settings.autoscaling != null ? 1 : 0

  name               = "${var.settings.cluster_identifier}-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.this[0].resource_id
  scalable_dimension = aws_appautoscaling_target.this[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.this[0].service_namespace

  target_tracking_scaling_policy_configuration {
    target_value = var.settings.autoscaling.target_cpu
    predefined_metric_specification {
      predefined_metric_type = "RDSReaderAverageCPUUtilization"
    }
    scale_in_cooldown  = var.settings.autoscaling.scale_in_cooldown
    scale_out_cooldown = var.settings.autoscaling.scale_out_cooldown
  }
}
