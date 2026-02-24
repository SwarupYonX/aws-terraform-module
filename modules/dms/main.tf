resource "aws_dms_replication_instance" "this" {
  replication_instance_id    = var.settings.replication_instance_id
  replication_instance_class = var.settings.replication_instance_class
  allocated_storage          = var.settings.allocated_storage
  vpc_security_group_ids     = var.settings.security_group_ids
  replication_subnet_group_id = aws_dms_replication_subnet_group.this.id
  multi_az                   = var.settings.multi_az
  publicly_accessible        = false
  tags                       = var.settings.tags
}
resource "aws_dms_replication_subnet_group" "this" {
  replication_subnet_group_id          = "${var.settings.replication_instance_id}-subnet-group"
  replication_subnet_group_description = "DMS subnet group"
  subnet_ids                           = var.settings.subnet_ids
  tags                                 = var.settings.tags
}
resource "aws_dms_endpoint" "source" {
  for_each      = { for ep in var.settings.endpoints : ep.endpoint_id => ep }
  endpoint_id   = each.value.endpoint_id
  endpoint_type = each.value.endpoint_type
  engine_name   = each.value.engine_name
  server_name   = each.value.server_name
  port          = each.value.port
  database_name = each.value.database_name
  username      = each.value.username
  password      = each.value.password
  ssl_mode      = each.value.ssl_mode
  tags          = var.settings.tags
}
resource "aws_dms_replication_task" "this" {
  for_each                  = { for task in var.settings.replication_tasks : task.replication_task_id => task }
  replication_task_id       = each.value.replication_task_id
  migration_type            = each.value.migration_type
  replication_instance_arn  = aws_dms_replication_instance.this.replication_instance_arn
  source_endpoint_arn       = aws_dms_endpoint.source[each.value.source_endpoint_id].endpoint_arn
  target_endpoint_arn       = aws_dms_endpoint.source[each.value.target_endpoint_id].endpoint_arn
  table_mappings            = each.value.table_mappings
  replication_task_settings = each.value.task_settings
  tags                      = var.settings.tags
}
