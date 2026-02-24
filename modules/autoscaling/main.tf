# --- Launch Template ---

resource "aws_launch_template" "this" {
  name        = var.settings.launch_template_name
  description = var.settings.launch_template_description
  image_id    = var.settings.image_id
  instance_type = var.settings.instance_type
  key_name      = var.settings.key_name
  user_data     = var.settings.user_data_base64

  vpc_security_group_ids = var.settings.vpc_security_group_ids

  dynamic "iam_instance_profile" {
    for_each = var.settings.iam_instance_profile_arn != null ? [1] : []
    content {
      arn = var.settings.iam_instance_profile_arn
    }
  }

  dynamic "block_device_mappings" {
    for_each = var.settings.block_device_mappings
    content {
      device_name = block_device_mappings.value.device_name
      ebs {
        volume_size           = block_device_mappings.value.volume_size
        volume_type           = block_device_mappings.value.volume_type
        encrypted             = block_device_mappings.value.encrypted
        kms_key_id            = block_device_mappings.value.kms_key_id
        delete_on_termination = block_device_mappings.value.delete_on_termination
      }
    }
  }

  monitoring {
    enabled = var.settings.enable_monitoring
  }

  dynamic "metadata_options" {
    for_each = var.settings.metadata_options != null ? [var.settings.metadata_options] : []
    content {
      http_endpoint               = metadata_options.value.http_endpoint
      http_tokens                 = metadata_options.value.http_tokens
      http_put_response_hop_limit = metadata_options.value.http_put_response_hop_limit
    }
  }

  tag_specifications {
    resource_type = "instance"
    tags = merge(var.settings.tags, {
      Name = var.settings.name
    })
  }

  tags = var.settings.tags

  lifecycle {
    create_before_destroy = true
  }
}

# --- Auto Scaling Group ---

resource "aws_autoscaling_group" "this" {
  name                = var.settings.name
  min_size            = var.settings.min_size
  max_size            = var.settings.max_size
  desired_capacity    = var.settings.desired_capacity
  vpc_zone_identifier = var.settings.subnet_ids

  health_check_type         = var.settings.health_check_type
  health_check_grace_period = var.settings.health_check_grace_period
  default_cooldown          = var.settings.default_cooldown
  force_delete              = var.settings.force_delete
  termination_policies      = var.settings.termination_policies
  target_group_arns         = var.settings.target_group_arns

  launch_template {
    id      = aws_launch_template.this.id
    version = "$Latest"
  }

  dynamic "instance_refresh" {
    for_each = var.settings.enable_instance_refresh ? [1] : []
    content {
      strategy = "Rolling"
      preferences {
        min_healthy_percentage = var.settings.instance_refresh_min_healthy
      }
    }
  }

  dynamic "tag" {
    for_each = merge(var.settings.tags, { Name = var.settings.name })
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

# --- Scaling Policies ---

resource "aws_autoscaling_policy" "this" {
  for_each = { for policy in var.settings.scaling_policies : policy.name => policy }

  name                   = each.value.name
  autoscaling_group_name = aws_autoscaling_group.this.name
  policy_type            = each.value.policy_type
  adjustment_type        = each.value.adjustment_type
  scaling_adjustment     = each.value.scaling_adjustment
  cooldown               = each.value.cooldown

  dynamic "target_tracking_configuration" {
    for_each = each.value.target_tracking != null ? [each.value.target_tracking] : []
    content {
      target_value = target_tracking_configuration.value.target_value
      predefined_metric_specification {
        predefined_metric_type = target_tracking_configuration.value.predefined_metric_type
      }
    }
  }
}

# --- Scheduled Actions ---

resource "aws_autoscaling_schedule" "this" {
  for_each = { for sched in var.settings.schedules : sched.name => sched }

  scheduled_action_name  = each.value.name
  autoscaling_group_name = aws_autoscaling_group.this.name
  min_size               = each.value.min_size
  max_size               = each.value.max_size
  desired_capacity       = each.value.desired_capacity
  recurrence             = each.value.recurrence
  start_time             = each.value.start_time
  end_time               = each.value.end_time
}
