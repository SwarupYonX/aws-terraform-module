resource "aws_emr_cluster" "this" {
  name          = var.settings.name
  release_label = var.settings.release_label
  applications  = var.settings.applications
  service_role  = var.settings.service_role
  log_uri       = var.settings.log_uri
  ec2_attributes {
    subnet_id                         = var.settings.subnet_id
    emr_managed_master_security_group = var.settings.master_security_group
    emr_managed_slave_security_group  = var.settings.slave_security_group
    instance_profile                  = var.settings.instance_profile
    key_name                          = var.settings.key_name
  }
  master_instance_group {
    instance_type  = var.settings.master_instance_type
    instance_count = 1
  }
  core_instance_group {
    instance_type  = var.settings.core_instance_type
    instance_count = var.settings.core_instance_count
  }
  dynamic "auto_termination_policy" {
    for_each = var.settings.idle_timeout != null ? [1] : []
    content { idle_timeout = var.settings.idle_timeout }
  }
  tags = var.settings.tags
}
