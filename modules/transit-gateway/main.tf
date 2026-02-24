# --- Transit Gateway ---

resource "aws_ec2_transit_gateway" "this" {
  description                     = var.settings.description
  amazon_side_asn                 = var.settings.amazon_side_asn
  auto_accept_shared_attachments  = var.settings.auto_accept_shared_attachments
  default_route_table_association = var.settings.default_route_table_association
  default_route_table_propagation = var.settings.default_route_table_propagation
  dns_support                     = var.settings.dns_support
  vpn_ecmp_support                = var.settings.vpn_ecmp_support

  tags = merge(var.settings.tags, {
    Name = var.settings.name
  })
}

# --- VPC Attachments ---

resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  for_each = { for att in var.settings.vpc_attachments : att.name => att }

  subnet_ids         = each.value.subnet_ids
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id             = each.value.vpc_id

  dns_support    = each.value.dns_support
  ipv6_support   = each.value.ipv6_support

  transit_gateway_default_route_table_association = each.value.route_table_association
  transit_gateway_default_route_table_propagation = each.value.route_table_propagation

  tags = merge(var.settings.tags, {
    Name = each.value.name
  })
}

# --- Transit Gateway Route Tables ---

resource "aws_ec2_transit_gateway_route_table" "this" {
  for_each = { for rt in var.settings.route_tables : rt.name => rt }

  transit_gateway_id = aws_ec2_transit_gateway.this.id

  tags = merge(var.settings.tags, {
    Name = each.value.name
  })
}

# --- Transit Gateway Routes ---

resource "aws_ec2_transit_gateway_route" "this" {
  for_each = {
    for route in var.settings.routes :
    "${route.route_table_name}-${route.destination_cidr}" => route
  }

  destination_cidr_block         = each.value.destination_cidr
  transit_gateway_attachment_id  = each.value.blackhole ? null : aws_ec2_transit_gateway_vpc_attachment.this[each.value.attachment_name].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.this[each.value.route_table_name].id
  blackhole                      = each.value.blackhole
}

# --- RAM Resource Share (for cross-account) ---

resource "aws_ram_resource_share" "this" {
  count = var.settings.share_transit_gateway ? 1 : 0

  name                      = "${var.settings.name}-share"
  allow_external_principals = var.settings.allow_external_principals

  tags = var.settings.tags
}

resource "aws_ram_resource_association" "this" {
  count = var.settings.share_transit_gateway ? 1 : 0

  resource_arn       = aws_ec2_transit_gateway.this.arn
  resource_share_arn = aws_ram_resource_share.this[0].arn
}
