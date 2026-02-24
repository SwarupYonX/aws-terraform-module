# --- OpenSearch Domain ---

resource "aws_opensearch_domain" "this" {
  domain_name    = var.settings.domain_name
  engine_version = var.settings.engine_version

  cluster_config {
    instance_type            = var.settings.instance_type
    instance_count           = var.settings.instance_count
    dedicated_master_enabled = var.settings.dedicated_master_enabled
    dedicated_master_type    = var.settings.dedicated_master_type
    dedicated_master_count   = var.settings.dedicated_master_count
    zone_awareness_enabled   = var.settings.zone_awareness_enabled

    dynamic "zone_awareness_config" {
      for_each = var.settings.zone_awareness_enabled ? [1] : []
      content {
        availability_zone_count = var.settings.availability_zone_count
      }
    }

    warm_enabled = var.settings.warm_enabled
    warm_type    = var.settings.warm_type
    warm_count   = var.settings.warm_count
  }

  ebs_options {
    ebs_enabled = true
    volume_type = var.settings.ebs_volume_type
    volume_size = var.settings.ebs_volume_size
    iops        = var.settings.ebs_iops
    throughput  = var.settings.ebs_throughput
  }

  encrypt_at_rest {
    enabled    = true
    kms_key_id = var.settings.kms_key_id
  }

  node_to_node_encryption {
    enabled = true
  }

  dynamic "vpc_options" {
    for_each = length(var.settings.subnet_ids) > 0 ? [1] : []
    content {
      subnet_ids         = var.settings.subnet_ids
      security_group_ids = var.settings.security_group_ids
    }
  }

  domain_endpoint_options {
    enforce_https       = true
    tls_security_policy = var.settings.tls_security_policy
  }

  dynamic "advanced_security_options" {
    for_each = var.settings.advanced_security_enabled ? [1] : []
    content {
      enabled                        = true
      internal_user_database_enabled = var.settings.internal_user_database_enabled
      master_user_options {
        master_user_name     = var.settings.master_user_name
        master_user_password = var.settings.master_user_password
      }
    }
  }

  auto_tune_options {
    desired_state = var.settings.auto_tune_enabled ? "ENABLED" : "DISABLED"
  }

  access_policies = var.settings.access_policies

  tags = var.settings.tags
}

# --- CloudWatch Log Groups ---

resource "aws_cloudwatch_log_group" "this" {
  for_each = toset(var.settings.log_types)

  name              = "/aws/opensearch/${var.settings.domain_name}/${each.value}"
  retention_in_days = var.settings.log_retention_days

  tags = var.settings.tags
}

resource "aws_cloudwatch_log_resource_policy" "this" {
  count = length(var.settings.log_types) > 0 ? 1 : 0

  policy_name = "${var.settings.domain_name}-log-policy"

  policy_document = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "es.amazonaws.com" }
      Action = [
        "logs:PutLogEvents",
        "logs:CreateLogStream"
      ]
      Resource = "${aws_cloudwatch_log_group.this[var.settings.log_types[0]].arn}:*"
    }]
  })
}
