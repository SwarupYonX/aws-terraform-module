# --- EFS File System ---

resource "aws_efs_file_system" "this" {
  encrypted        = var.settings.encrypted
  kms_key_id       = var.settings.kms_key_id
  performance_mode = var.settings.performance_mode
  throughput_mode  = var.settings.throughput_mode
  provisioned_throughput_in_mibps = var.settings.throughput_mode == "provisioned" ? var.settings.provisioned_throughput : null

  dynamic "lifecycle_policy" {
    for_each = var.settings.transition_to_ia != null ? [1] : []
    content {
      transition_to_ia = var.settings.transition_to_ia
    }
  }

  tags = merge(var.settings.tags, {
    Name = var.settings.name
  })
}

# --- EFS Backup Policy ---

resource "aws_efs_backup_policy" "this" {
  file_system_id = aws_efs_file_system.this.id

  backup_policy {
    status = var.settings.enable_backup ? "ENABLED" : "DISABLED"
  }
}

# --- EFS Mount Targets ---

resource "aws_efs_mount_target" "this" {
  for_each = toset(var.settings.subnet_ids)

  file_system_id  = aws_efs_file_system.this.id
  subnet_id       = each.value
  security_groups = var.settings.security_group_ids
}

# --- EFS Access Points ---

resource "aws_efs_access_point" "this" {
  for_each = { for ap in var.settings.access_points : ap.name => ap }

  file_system_id = aws_efs_file_system.this.id

  posix_user {
    uid = each.value.posix_user.uid
    gid = each.value.posix_user.gid
  }

  root_directory {
    path = each.value.root_directory.path
    creation_info {
      owner_uid   = each.value.root_directory.owner_uid
      owner_gid   = each.value.root_directory.owner_gid
      permissions = each.value.root_directory.permissions
    }
  }

  tags = merge(var.settings.tags, {
    Name = each.value.name
  })
}

# --- EFS File System Policy ---

resource "aws_efs_file_system_policy" "this" {
  count = var.settings.file_system_policy != null ? 1 : 0

  file_system_id = aws_efs_file_system.this.id
  policy         = var.settings.file_system_policy
}
