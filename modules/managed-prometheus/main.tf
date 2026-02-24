resource "aws_prometheus_workspace" "this" {
  alias = var.settings.workspace_alias
  tags  = var.settings.tags
}
resource "aws_prometheus_alert_manager_definition" "this" {
  count        = var.settings.alert_manager_definition != null ? 1 : 0
  workspace_id = aws_prometheus_workspace.this.id
  definition   = var.settings.alert_manager_definition
}
resource "aws_prometheus_rule_group_namespace" "this" {
  for_each     = { for rg in var.settings.rule_groups : rg.name => rg }
  workspace_id = aws_prometheus_workspace.this.id
  name         = each.value.name
  data         = each.value.data
}
