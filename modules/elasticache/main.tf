# --- ElastiCache Subnet Group ---

resource "aws_elasticache_subnet_group" "this" {
  count = var.settings.create_subnet_group ? 1 : 0

  name       = "${var.settings.name}-subnet-group"
  subnet_ids = var.settings.subnet_ids

  tags = var.settings.tags
}

# --- ElastiCache Parameter Group ---

resource "aws_elasticache_parameter_group" "this" {
  count = var.settings.parameter_group != null ? 1 : 0

  name   = var.settings.parameter_group.name
  family = var.settings.parameter_group.family

  dynamic "parameter" {
    for_each = var.settings.parameter_group.parameters
    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  tags = var.settings.tags
}

# --- ElastiCache Replication Group (Redis) ---

resource "aws_elasticache_replication_group" "this" {
  count = var.settings.engine == "redis" ? 1 : 0

  replication_group_id = var.settings.name
  description          = var.settings.description
  engine               = "redis"
  engine_version       = var.settings.engine_version
  node_type            = var.settings.node_type
  port                 = var.settings.port

  num_cache_clusters = var.settings.num_cache_clusters
  num_node_groups    = var.settings.num_node_groups
  replicas_per_node_group = var.settings.replicas_per_node_group

  automatic_failover_enabled = var.settings.automatic_failover_enabled
  multi_az_enabled           = var.settings.multi_az_enabled
  at_rest_encryption_enabled = true
  transit_encryption_enabled = var.settings.transit_encryption_enabled
  auth_token                 = var.settings.auth_token
  kms_key_id                 = var.settings.kms_key_id

  subnet_group_name  = var.settings.create_subnet_group ? aws_elasticache_subnet_group.this[0].name : var.settings.subnet_group_name
  security_group_ids = var.settings.security_group_ids
  parameter_group_name = var.settings.parameter_group != null ? aws_elasticache_parameter_group.this[0].name : var.settings.parameter_group_name

  snapshot_retention_limit = var.settings.snapshot_retention_limit
  snapshot_window          = var.settings.snapshot_window
  maintenance_window       = var.settings.maintenance_window

  auto_minor_version_upgrade = var.settings.auto_minor_version_upgrade
  apply_immediately          = var.settings.apply_immediately

  dynamic "log_delivery_configuration" {
    for_each = var.settings.log_delivery_configurations
    content {
      destination      = log_delivery_configuration.value.destination
      destination_type = log_delivery_configuration.value.destination_type
      log_format       = log_delivery_configuration.value.log_format
      log_type         = log_delivery_configuration.value.log_type
    }
  }

  tags = var.settings.tags
}

# --- ElastiCache Cluster (Memcached) ---

resource "aws_elasticache_cluster" "this" {
  count = var.settings.engine == "memcached" ? 1 : 0

  cluster_id         = var.settings.name
  engine             = "memcached"
  engine_version     = var.settings.engine_version
  node_type          = var.settings.node_type
  num_cache_nodes    = var.settings.num_cache_clusters
  port               = var.settings.port

  subnet_group_name  = var.settings.create_subnet_group ? aws_elasticache_subnet_group.this[0].name : var.settings.subnet_group_name
  security_group_ids = var.settings.security_group_ids
  parameter_group_name = var.settings.parameter_group != null ? aws_elasticache_parameter_group.this[0].name : var.settings.parameter_group_name

  maintenance_window = var.settings.maintenance_window
  apply_immediately  = var.settings.apply_immediately

  tags = var.settings.tags
}
