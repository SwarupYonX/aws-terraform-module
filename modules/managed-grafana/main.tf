resource "aws_grafana_workspace" "this" {
  name                     = var.settings.name
  account_access_type      = var.settings.account_access_type
  authentication_providers = var.settings.authentication_providers
  permission_type          = var.settings.permission_type
  role_arn                 = var.settings.role_arn
  data_sources             = var.settings.data_sources
  tags                     = var.settings.tags
}
resource "aws_grafana_role_association" "this" {
  for_each     = { for ra in var.settings.role_associations : "${ra.role}-${md5(join(",", ra.user_ids))}" => ra }
  workspace_id = aws_grafana_workspace.this.id
  role         = each.value.role
  user_ids     = each.value.user_ids
}
