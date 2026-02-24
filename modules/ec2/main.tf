# --- EC2 Instance ---

resource "aws_instance" "this" {
  for_each = { for inst in var.settings.instances : inst.name => inst }

  ami                    = each.value.ami
  instance_type          = each.value.instance_type
  key_name               = each.value.key_name
  subnet_id              = each.value.subnet_id
  vpc_security_group_ids = each.value.vpc_security_group_ids

  iam_instance_profile = each.value.iam_instance_profile
  user_data           = each.value.user_data
  user_data_base64    = each.value.user_data_base64

  associate_public_ip_address = each.value.associate_public_ip_address
  monitoring                  = each.value.monitoring
  disable_api_termination     = each.value.disable_api_termination

  dynamic "root_block_device" {
    for_each = each.value.root_block_device != null ? [each.value.root_block_device] : []
    content {
      volume_type           = root_block_device.value.volume_type
      volume_size           = root_block_device.value.volume_size
      iops                  = root_block_device.value.iops
      throughput            = root_block_device.value.throughput
      encrypted             = root_block_device.value.encrypted
      kms_key_id            = root_block_device.value.kms_key_id
      delete_on_termination = root_block_device.value.delete_on_termination
    }
  }

  dynamic "ebs_block_device" {
    for_each = each.value.ebs_block_devices
    content {
      device_name           = ebs_block_device.value.device_name
      volume_type           = ebs_block_device.value.volume_type
      volume_size           = ebs_block_device.value.volume_size
      iops                  = ebs_block_device.value.iops
      encrypted             = ebs_block_device.value.encrypted
      kms_key_id            = ebs_block_device.value.kms_key_id
      delete_on_termination = ebs_block_device.value.delete_on_termination
    }
  }

  tags = merge(var.settings.tags, each.value.tags, {
    Name = each.value.name
  })
}

# --- Elastic IPs ---

resource "aws_eip" "this" {
  for_each = {
    for inst in var.settings.instances : inst.name => inst
    if inst.create_eip
  }

  instance = aws_instance.this[each.key].id
  domain   = "vpc"

  tags = merge(var.settings.tags, {
    Name = "${each.value.name}-eip"
  })
}
