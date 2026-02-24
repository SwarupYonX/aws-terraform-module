resource "aws_batch_compute_environment" "this" {
  for_each = { for ce in var.settings.compute_environments : ce.name => ce }
  name = each.value.name
  type                     = "MANAGED"
  state                    = each.value.state
  service_role             = each.value.service_role
  compute_resources {
    type               = each.value.compute_type
    max_vcpus          = each.value.max_vcpus
    min_vcpus          = each.value.min_vcpus
    desired_vcpus      = each.value.desired_vcpus
    instance_type      = each.value.instance_types
    subnets            = each.value.subnet_ids
    security_group_ids = each.value.security_group_ids
    instance_role      = each.value.instance_role
  }
  tags = var.settings.tags
}
resource "aws_batch_job_queue" "this" {
  for_each = { for jq in var.settings.job_queues : jq.name => jq }
  name     = each.value.name
  state    = each.value.state
  priority = each.value.priority
  compute_environment_order {
    order               = 1
    compute_environment = aws_batch_compute_environment.this[each.value.compute_environment_name].arn
  }
  tags = var.settings.tags
}
resource "aws_batch_job_definition" "this" {
  for_each              = { for jd in var.settings.job_definitions : jd.name => jd }
  name                  = each.value.name
  type                  = each.value.type
  container_properties  = each.value.container_properties
  platform_capabilities = each.value.platform_capabilities
  tags                  = var.settings.tags
}
