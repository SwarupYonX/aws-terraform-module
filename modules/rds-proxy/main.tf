# --- RDS Proxy ---

resource "aws_db_proxy" "this" {
  name                   = var.settings.name
  debug_logging          = var.settings.debug_logging
  engine_family          = var.settings.engine_family
  idle_client_timeout    = var.settings.idle_client_timeout
  require_tls            = var.settings.require_tls
  role_arn               = var.settings.role_arn
  vpc_security_group_ids = var.settings.vpc_security_group_ids
  vpc_subnet_ids         = var.settings.vpc_subnet_ids

  dynamic "auth" {
    for_each = var.settings.auth_configs
    content {
      auth_scheme = auth.value.auth_scheme
      description = auth.value.description
      iam_auth    = auth.value.iam_auth
      secret_arn  = auth.value.secret_arn
    }
  }

  tags = var.settings.tags
}

# --- Default Target Group ---

resource "aws_db_proxy_default_target_group" "this" {
  db_proxy_name = aws_db_proxy.this.name

  connection_pool_config {
    max_connections_percent      = var.settings.max_connections_percent
    max_idle_connections_percent = var.settings.max_idle_connections_percent
    connection_borrow_timeout    = var.settings.connection_borrow_timeout
    session_pinning_filters      = var.settings.session_pinning_filters
  }
}

# --- Proxy Target ---

resource "aws_db_proxy_target" "this" {
  db_proxy_name          = aws_db_proxy.this.name
  target_group_name      = aws_db_proxy_default_target_group.this.name
  db_instance_identifier = var.settings.db_instance_identifier
  db_cluster_identifier  = var.settings.db_cluster_identifier
}

# --- Proxy Endpoints ---

resource "aws_db_proxy_endpoint" "this" {
  for_each = { for ep in var.settings.endpoints : ep.name => ep }

  db_proxy_name          = aws_db_proxy.this.name
  db_proxy_endpoint_name = each.value.name
  vpc_subnet_ids         = each.value.vpc_subnet_ids
  vpc_security_group_ids = each.value.vpc_security_group_ids
  target_role            = each.value.target_role

  tags = merge(var.settings.tags, each.value.tags)
}

# --- CloudWatch Log Group ---

resource "aws_cloudwatch_log_group" "this" {
  count = var.settings.create_log_group ? 1 : 0

  name              = "/aws/rds/proxy/${var.settings.name}"
  retention_in_days = var.settings.log_retention_days

  tags = var.settings.tags
}
