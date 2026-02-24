# --- VPN Gateway ---

resource "aws_vpn_gateway" "this" {
  vpc_id          = var.settings.vpc_id
  amazon_side_asn = var.settings.amazon_side_asn

  tags = merge(var.settings.tags, {
    Name = var.settings.name
  })
}

# --- VPN Connections ---

resource "aws_vpn_connection" "this" {
  for_each = { for conn in var.settings.vpn_connections : conn.name => conn }

  vpn_gateway_id      = aws_vpn_gateway.this.id
  customer_gateway_id = each.value.customer_gateway_id
  type                = each.value.type
  static_routes_only  = each.value.static_routes_only

  tunnel1_preshared_key = each.value.tunnel1_preshared_key
  tunnel2_preshared_key = each.value.tunnel2_preshared_key

  tags = merge(var.settings.tags, {
    Name = each.value.name
  })
}

# --- VPN Connection Routes ---

resource "aws_vpn_connection_route" "this" {
  for_each = {
    for pair in flatten([
      for conn in var.settings.vpn_connections : [
        for cidr in conn.static_routes : {
          key                    = "${conn.name}-${cidr}"
          vpn_connection_id      = conn.name
          destination_cidr_block = cidr
        }
      ] if conn.static_routes_only
    ]) : pair.key => pair
  }

  vpn_connection_id      = aws_vpn_connection.this[each.value.vpn_connection_id].id
  destination_cidr_block = each.value.destination_cidr_block
}
