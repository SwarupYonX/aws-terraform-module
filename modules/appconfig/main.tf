resource "aws_appconfig_application" "this" {
  name        = var.settings.application_name
  description = var.settings.description
  tags        = var.settings.tags
}
resource "aws_appconfig_environment" "this" {
  for_each       = { for env in var.settings.environments : env.name => env }
  application_id = aws_appconfig_application.this.id
  name           = each.value.name
  description    = each.value.description
  tags           = merge(var.settings.tags, each.value.tags)
}
resource "aws_appconfig_configuration_profile" "this" {
  for_each       = { for cp in var.settings.configuration_profiles : cp.name => cp }
  application_id = aws_appconfig_application.this.id
  name           = each.value.name
  location_uri   = each.value.location_uri
  type           = each.value.type
  tags           = var.settings.tags
}
resource "aws_appconfig_hosted_configuration_version" "this" {
  for_each               = { for cp in var.settings.configuration_profiles : cp.name => cp if cp.content != null }
  application_id         = aws_appconfig_application.this.id
  configuration_profile_id = aws_appconfig_configuration_profile.this[each.key].configuration_profile_id
  content                = each.value.content
  content_type           = each.value.content_type
}
