# --- KMS Key ---

resource "aws_kms_key" "this" {
  for_each = { for key in var.settings.keys : key.alias => key }

  description             = each.value.description
  deletion_window_in_days = each.value.deletion_window_in_days
  enable_key_rotation     = each.value.enable_key_rotation
  rotation_period_in_days = each.value.rotation_period_in_days
  key_usage               = each.value.key_usage
  customer_master_key_spec = each.value.key_spec
  multi_region            = each.value.multi_region
  policy                  = each.value.policy

  tags = merge(var.settings.tags, each.value.tags)
}

# --- KMS Alias ---

resource "aws_kms_alias" "this" {
  for_each = { for key in var.settings.keys : key.alias => key }

  name          = "alias/${each.value.alias}"
  target_key_id = aws_kms_key.this[each.key].key_id
}

# --- KMS Grants ---

resource "aws_kms_grant" "this" {
  for_each = {
    for pair in flatten([
      for key in var.settings.keys : [
        for grant in key.grants : {
          key_alias         = key.alias
          name              = grant.name
          grantee_principal = grant.grantee_principal
          operations        = grant.operations
        }
      ]
    ]) : "${pair.key_alias}-${pair.name}" => pair
  }

  name              = each.value.name
  key_id            = aws_kms_key.this[each.value.key_alias].key_id
  grantee_principal = each.value.grantee_principal
  operations        = each.value.operations
}
