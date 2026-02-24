resource "aws_apprunner_service" "this" {
  service_name = var.settings.service_name
  source_configuration {
    auto_deployments_enabled = var.settings.auto_deploy
    dynamic "image_repository" {
      for_each = var.settings.image_repository != null ? [var.settings.image_repository] : []
      content {
        image_identifier      = image_repository.value.image_uri
        image_repository_type = image_repository.value.type
        image_configuration { port = image_repository.value.port }
      }
    }
    dynamic "authentication_configuration" {
      for_each = var.settings.access_role_arn != null ? [1] : []
      content { access_role_arn = var.settings.access_role_arn }
    }
  }
  instance_configuration {
    cpu               = var.settings.cpu
    memory            = var.settings.memory
    instance_role_arn = var.settings.instance_role_arn
  }
  dynamic "network_configuration" {
    for_each = var.settings.vpc_connector_arn != null ? [1] : []
    content {
      egress_configuration {
        egress_type       = "VPC"
        vpc_connector_arn = var.settings.vpc_connector_arn
      }
    }
  }
  dynamic "health_check_configuration" {
    for_each = var.settings.health_check != null ? [var.settings.health_check] : []
    content {
      protocol            = health_check_configuration.value.protocol
      path                = health_check_configuration.value.path
      interval            = health_check_configuration.value.interval
      timeout             = health_check_configuration.value.timeout
      healthy_threshold   = health_check_configuration.value.healthy_threshold
      unhealthy_threshold = health_check_configuration.value.unhealthy_threshold
    }
  }
  tags = var.settings.tags
}
resource "aws_apprunner_auto_scaling_configuration_version" "this" {
  count                            = var.settings.autoscaling != null ? 1 : 0
  auto_scaling_configuration_name  = "${var.settings.service_name}-autoscaling"
  max_concurrency                  = var.settings.autoscaling.max_concurrency
  max_size                         = var.settings.autoscaling.max_size
  min_size                         = var.settings.autoscaling.min_size
  tags                             = var.settings.tags
}
resource "aws_apprunner_vpc_connector" "this" {
  count              = var.settings.create_vpc_connector ? 1 : 0
  vpc_connector_name = "${var.settings.service_name}-vpc-connector"
  subnets            = var.settings.connector_subnet_ids
  security_groups    = var.settings.connector_security_group_ids
  tags               = var.settings.tags
}
