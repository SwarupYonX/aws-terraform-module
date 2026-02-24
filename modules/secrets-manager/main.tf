# --- Secrets Manager Secrets ---

resource "aws_secretsmanager_secret" "this" {
  for_each = { for secret in var.settings.secrets : secret.name => secret }

  name                    = each.value.name
  description             = each.value.description
  recovery_window_in_days = var.settings.recovery_window_in_days

  tags = var.settings.tags
}

resource "aws_secretsmanager_secret_version" "this" {
  for_each = {
    for secret in var.settings.secrets : secret.name => secret
    if secret.secret_string != null
  }

  secret_id     = aws_secretsmanager_secret.this[each.key].id
  secret_string = each.value.secret_string
}
