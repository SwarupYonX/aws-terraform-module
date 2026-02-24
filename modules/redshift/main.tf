# --- Redshift Cluster ---
resource "aws_redshift_cluster" "this" {
  cluster_identifier        = var.settings.cluster_identifier
  database_name             = var.settings.database_name
  master_username           = var.settings.master_username
  master_password           = var.settings.master_password
  node_type                 = var.settings.node_type
  cluster_type              = var.settings.number_of_nodes > 1 ? "multi-node" : "single-node"
  number_of_nodes           = var.settings.number_of_nodes
  port                      = var.settings.port
  cluster_subnet_group_name = var.settings.create_subnet_group ? aws_redshift_subnet_group.this[0].name : var.settings.subnet_group_name
  vpc_security_group_ids    = var.settings.vpc_security_group_ids
  publicly_accessible       = var.settings.publicly_accessible
  encrypted                 = true
  kms_key_id                = var.settings.kms_key_id
  skip_final_snapshot       = var.settings.skip_final_snapshot
  automated_snapshot_retention_period = var.settings.snapshot_retention_period
  tags = var.settings.tags
}
resource "aws_redshift_subnet_group" "this" {
  count      = var.settings.create_subnet_group ? 1 : 0
  name       = "${var.settings.cluster_identifier}-subnet-group"
  subnet_ids = var.settings.subnet_ids
  tags       = var.settings.tags
}
resource "aws_redshift_parameter_group" "this" {
  count  = var.settings.parameter_group != null ? 1 : 0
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
