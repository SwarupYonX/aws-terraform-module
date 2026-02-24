# --- RDS PostgreSQL Instance ---

resource "aws_db_instance" "this" {
  identifier     = var.settings.identifier
  engine         = "postgres"
  engine_version = var.settings.engine_version
  instance_class = var.settings.instance_class

  allocated_storage     = var.settings.allocated_storage
  max_allocated_storage = var.settings.max_allocated_storage
  storage_type          = var.settings.storage_type
  storage_encrypted     = true

  db_name  = var.settings.db_name
  username = var.settings.master_username
  password = var.settings.master_password

  db_subnet_group_name   = var.settings.db_subnet_group_name
  vpc_security_group_ids = var.settings.vpc_security_group_ids

  multi_az            = var.settings.multi_az
  publicly_accessible = false
  skip_final_snapshot = var.settings.skip_final_snapshot
  final_snapshot_identifier = var.settings.skip_final_snapshot ? null : "${var.settings.identifier}-final-snapshot"

  backup_retention_period = var.settings.backup_retention_period
  backup_window           = var.settings.backup_window
  maintenance_window      = var.settings.maintenance_window

  iam_database_authentication_enabled = true

  tags = var.settings.tags
}

# --- RDS Proxy ---

resource "aws_db_proxy" "this" {
  count = var.settings.create_rds_proxy ? 1 : 0

  name                   = var.settings.rds_proxy_name
  debug_logging          = false
  engine_family          = "POSTGRESQL"
  idle_client_timeout    = 1800
  require_tls            = true
  role_arn               = var.settings.rds_proxy_role_arn
  vpc_security_group_ids = var.settings.vpc_security_group_ids
  vpc_subnet_ids         = var.settings.vpc_subnet_ids

  auth {
    auth_scheme = "SECRETS"
    description = "RDS Proxy auth using Secrets Manager"
    iam_auth    = "REQUIRED"
    secret_arn  = var.settings.rds_proxy_secret_arn
  }

  tags = var.settings.tags
}

resource "aws_db_proxy_default_target_group" "this" {
  count = var.settings.create_rds_proxy ? 1 : 0

  db_proxy_name = aws_db_proxy.this[0].name

  connection_pool_config {
    max_connections_percent      = 100
    max_idle_connections_percent = 50
    connection_borrow_timeout    = 120
  }
}

resource "aws_db_proxy_target" "this" {
  count = var.settings.create_rds_proxy ? 1 : 0

  db_proxy_name          = aws_db_proxy.this[0].name
  target_group_name      = aws_db_proxy_default_target_group.this[0].name
  db_instance_identifier = aws_db_instance.this.identifier
}

# --- IAM Role for RDS Proxy ---

resource "aws_iam_role" "rds_proxy" {
  count = var.settings.create_rds_proxy && var.settings.rds_proxy_role_arn == null ? 1 : 0

  name = "${var.settings.rds_proxy_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })

  tags = var.settings.tags
}

resource "aws_iam_role_policy" "rds_proxy_secrets" {
  count = var.settings.create_rds_proxy && var.settings.rds_proxy_role_arn == null ? 1 : 0

  name = "${var.settings.rds_proxy_name}-secrets-policy"
  role = aws_iam_role.rds_proxy[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = [var.settings.rds_proxy_secret_arn]
      }
    ]
  })
}
