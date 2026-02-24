# --- FSx File Systems ---
# Supports Lustre, ONTAP, OpenZFS, and Windows

resource "aws_fsx_lustre_file_system" "this" {
  for_each = { for fs in var.settings.lustre_file_systems : fs.name => fs }

  subnet_ids                = each.value.subnet_ids
  storage_capacity          = each.value.storage_capacity
  deployment_type           = each.value.deployment_type
  storage_type              = each.value.storage_type
  per_unit_storage_throughput = each.value.per_unit_storage_throughput
  security_group_ids        = each.value.security_group_ids
  kms_key_id                = each.value.kms_key_id
  auto_import_policy        = each.value.auto_import_policy
  import_path               = each.value.import_path
  export_path               = each.value.export_path

  tags = merge(var.settings.tags, { Name = each.value.name })
}

resource "aws_fsx_ontap_file_system" "this" {
  for_each = { for fs in var.settings.ontap_file_systems : fs.name => fs }

  subnet_ids                  = each.value.subnet_ids
  preferred_subnet_id         = each.value.preferred_subnet_id
  storage_capacity            = each.value.storage_capacity
  deployment_type             = each.value.deployment_type
  throughput_capacity         = each.value.throughput_capacity
  security_group_ids          = each.value.security_group_ids
  kms_key_id                  = each.value.kms_key_id
  automatic_backup_retention_days = each.value.backup_retention_days

  tags = merge(var.settings.tags, { Name = each.value.name })
}

resource "aws_fsx_openzfs_file_system" "this" {
  for_each = { for fs in var.settings.openzfs_file_systems : fs.name => fs }

  subnet_ids         = each.value.subnet_ids
  storage_capacity   = each.value.storage_capacity
  deployment_type    = each.value.deployment_type
  throughput_capacity = each.value.throughput_capacity
  security_group_ids = each.value.security_group_ids
  kms_key_id         = each.value.kms_key_id

  tags = merge(var.settings.tags, { Name = each.value.name })
}

resource "aws_fsx_windows_file_system" "this" {
  for_each = { for fs in var.settings.windows_file_systems : fs.name => fs }

  subnet_ids            = each.value.subnet_ids
  storage_capacity      = each.value.storage_capacity
  throughput_capacity    = each.value.throughput_capacity
  security_group_ids    = each.value.security_group_ids
  kms_key_id            = each.value.kms_key_id
  active_directory_id   = each.value.active_directory_id
  deployment_type       = each.value.deployment_type
  preferred_subnet_id   = each.value.preferred_subnet_id
  automatic_backup_retention_days = each.value.backup_retention_days

  tags = merge(var.settings.tags, { Name = each.value.name })
}
