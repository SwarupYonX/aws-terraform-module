resource "aws_msk_cluster" "this" {
  cluster_name           = var.settings.cluster_name
  kafka_version          = var.settings.kafka_version
  number_of_broker_nodes = var.settings.number_of_broker_nodes
  broker_node_group_info {
    instance_type   = var.settings.instance_type
    client_subnets  = var.settings.subnet_ids
    security_groups = var.settings.security_group_ids
    storage_info {
      ebs_storage_info {
        volume_size = var.settings.ebs_volume_size
      }
    }
  }
  encryption_info {
    encryption_in_transit {
      client_broker = var.settings.encryption_in_transit
    }
    encryption_at_rest_kms_key_arn = var.settings.kms_key_arn
  }
  dynamic "logging_info" {
    for_each = var.settings.cloudwatch_log_group != null ? [1] : []
    content {
      broker_logs {
        cloudwatch_logs {
          enabled   = true
          log_group = var.settings.cloudwatch_log_group
        }
      }
    }
  }
  tags = var.settings.tags
}
resource "aws_msk_configuration" "this" {
  count             = var.settings.server_properties != null ? 1 : 0
  name              = "${var.settings.cluster_name}-config"
  kafka_versions    = [var.settings.kafka_version]
  server_properties = var.settings.server_properties
}
