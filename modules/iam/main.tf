# --- IAM Roles ---

resource "aws_iam_role" "this" {
  for_each = { for role in var.settings.roles : role.name => role }

  name        = each.value.name
  description = each.value.description
  path        = each.value.path

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      for principal in each.value.trusted_principals : {
        Effect = "Allow"
        Action = "sts:AssumeRole"
        Principal = principal.type == "Service" ? {
          Service = principal.identifiers
        } : {
          AWS = principal.identifiers
        }
        Condition = principal.conditions != null ? {
          for cond in principal.conditions : cond.test => {
            (cond.variable) = cond.values
          }
        } : null
      }
    ]
  })

  max_session_duration = each.value.max_session_duration

  tags = merge(var.settings.tags, each.value.tags)
}

resource "aws_iam_role_policy_attachment" "managed" {
  for_each = {
    for pair in flatten([
      for role in var.settings.roles : [
        for arn in role.managed_policy_arns : {
          key        = "${role.name}-${md5(arn)}"
          role_name  = role.name
          policy_arn = arn
        }
      ]
    ]) : pair.key => pair
  }

  role       = aws_iam_role.this[each.value.role_name].name
  policy_arn = each.value.policy_arn
}

resource "aws_iam_role_policy" "inline" {
  for_each = {
    for pair in flatten([
      for role in var.settings.roles : [
        for pol in role.inline_policies : {
          key       = "${role.name}-${pol.name}"
          role_name = role.name
          name      = pol.name
          policy    = pol.policy
        }
      ]
    ]) : pair.key => pair
  }

  name   = each.value.name
  role   = aws_iam_role.this[each.value.role_name].id
  policy = each.value.policy
}

# --- IAM Instance Profiles ---

resource "aws_iam_instance_profile" "this" {
  for_each = {
    for role in var.settings.roles : role.name => role
    if role.create_instance_profile
  }

  name = "${each.value.name}-profile"
  role = aws_iam_role.this[each.key].name

  tags = merge(var.settings.tags, each.value.tags)
}

# --- IAM Policies ---

resource "aws_iam_policy" "this" {
  for_each = { for pol in var.settings.policies : pol.name => pol }

  name        = each.value.name
  description = each.value.description
  path        = each.value.path
  policy      = each.value.policy

  tags = merge(var.settings.tags, each.value.tags)
}

# --- IAM Users ---

resource "aws_iam_user" "this" {
  for_each = { for user in var.settings.users : user.name => user }

  name          = each.value.name
  path          = each.value.path
  force_destroy = each.value.force_destroy

  tags = merge(var.settings.tags, each.value.tags)
}

resource "aws_iam_user_group_membership" "this" {
  for_each = {
    for user in var.settings.users : user.name => user
    if length(user.groups) > 0
  }

  user   = aws_iam_user.this[each.key].name
  groups = each.value.groups
}

# --- IAM Groups ---

resource "aws_iam_group" "this" {
  for_each = { for grp in var.settings.groups : grp.name => grp }

  name = each.value.name
  path = each.value.path
}

resource "aws_iam_group_policy_attachment" "this" {
  for_each = {
    for pair in flatten([
      for grp in var.settings.groups : [
        for arn in grp.policy_arns : {
          key        = "${grp.name}-${md5(arn)}"
          group_name = grp.name
          policy_arn = arn
        }
      ]
    ]) : pair.key => pair
  }

  group      = aws_iam_group.this[each.value.group_name].name
  policy_arn = each.value.policy_arn
}

# --- IAM OIDC Provider ---

resource "aws_iam_openid_connect_provider" "this" {
  for_each = { for oidc in var.settings.oidc_providers : oidc.url => oidc }

  url             = each.value.url
  client_id_list  = each.value.client_id_list
  thumbprint_list = each.value.thumbprint_list

  tags = var.settings.tags
}

# --- IAM Account Password Policy ---

resource "aws_iam_account_password_policy" "this" {
  count = var.settings.account_password_policy != null ? 1 : 0

  minimum_password_length        = var.settings.account_password_policy.minimum_password_length
  require_lowercase_characters   = var.settings.account_password_policy.require_lowercase
  require_uppercase_characters   = var.settings.account_password_policy.require_uppercase
  require_numbers                = var.settings.account_password_policy.require_numbers
  require_symbols                = var.settings.account_password_policy.require_symbols
  max_password_age               = var.settings.account_password_policy.max_password_age
  password_reuse_prevention      = var.settings.account_password_policy.password_reuse_prevention
  allow_users_to_change_password = var.settings.account_password_policy.allow_users_to_change_password
}
