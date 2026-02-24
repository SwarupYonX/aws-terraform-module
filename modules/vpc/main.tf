resource "aws_vpc" "this" {
  cidr_block           = var.settings.cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.settings.tags, {
    Name = var.settings.name
  })
}

resource "aws_subnet" "this" {
  for_each = { for subnet in var.settings.subnets : subnet.name => subnet }

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr_block
  availability_zone = each.value.availability_zone

  tags = merge(var.settings.tags, {
    Name = each.value.name
  })
}

resource "aws_db_subnet_group" "this" {
  count = var.settings.create_db_subnet_group ? 1 : 0

  name       = "${var.settings.name}-db-subnet-group"
  subnet_ids = [for subnet in aws_subnet.this : subnet.id]

  tags = merge(var.settings.tags, {
    Name = "${var.settings.name}-db-subnet-group"
  })
}

resource "aws_security_group" "this" {
  for_each = { for sg in var.settings.security_groups : sg.name => sg }

  name        = each.value.name
  description = each.value.description
  vpc_id      = aws_vpc.this.id

  dynamic "ingress" {
    for_each = each.value.ingress_rules
    content {
      description     = ingress.value.description
      from_port       = ingress.value.from_port
      to_port         = ingress.value.to_port
      protocol        = ingress.value.protocol
      cidr_blocks     = lookup(ingress.value, "cidr_blocks", null)
      security_groups = lookup(ingress.value, "security_groups", null)
      self            = lookup(ingress.value, "self", null)
    }
  }

  dynamic "egress" {
    for_each = each.value.egress_rules
    content {
      description = egress.value.description
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = lookup(egress.value, "cidr_blocks", null)
    }
  }

  tags = merge(var.settings.tags, {
    Name = each.value.name
  })
}
