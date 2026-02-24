# --- MemoryDB Cluster ---

resource "aws_memorydb_cluster" "this" {
  name                 = var.settings.name
  node_type            = var.settings.node_type
  num_shards           = var.settings.num_shards
  num_replicas_per_shard = var.settings.num_replicas_per_shard
  engine_version       = var.settings.engine_version
  port                 = var.settings.port
  tls_enabled          = var.settings.tls_enabled

  subnet_group_name  = var.settings.create_subnet_group ? aws_memorydb_subnet_group.this[0].name : var.settings.subnet_group_name
  security_group_ids = var.settings.security_group_ids
  parameter_group_name = var.settings.create_parameter_group ? aws_memorydb_parameter_group.this[0].name : var.settings.parameter_group_name
  acl_name           = var.settings.create_acl ? aws_memorydb_acl.this[0].name : var.settings.acl_name
  kms_key_arn        = var.settings.kms_key_arn

  snapshot_retention_limit = var.settings.snapshot_retention_limit
  snapshot_window          = var.settings.snapshot_window
  maintenance_window       = var.settings.maintenance_window
  auto_minor_version_upgrade = var.settings.auto_minor_version_upgrade

  tags = var.settings.tags
}

# --- Subnet Group ---

resource "aws_memorydb_subnet_group" "this" {
  count = var.settings.create_subnet_group ? 1 : 0

  name       = "${var.settings.name}-subnet-group"
  subnet_ids = var.settings.subnet_ids

  tags = var.settings.tags
}

# --- Parameter Group ---

resource "aws_memorydb_parameter_group" "this" {
  count = var.settings.create_parameter_group ? 1 : 0

  name   = "${var.settings.name}-params"
  family = var.settings.parameter_group_family

  dynamic "parameter" {
    for_each = var.settings.parameters
    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  tags = var.settings.tags
}

# --- ACL ---

resource "aws_memorydb_acl" "this" {
  count = var.settings.create_acl ? 1 : 0

  name       = "${var.settings.name}-acl"
  user_names = [for user in aws_memorydb_user.this : user.user_name]

  tags = var.settings.tags
}

# --- Users ---

resource "aws_memorydb_user" "this" {
  for_each = { for user in var.settings.users : user.user_name => user }

  user_name     = each.value.user_name
  access_string = each.value.access_string

  authentication_mode {
    type      = each.value.auth_type
    passwords = each.value.passwords
  }

  tags = var.settings.tags
}
