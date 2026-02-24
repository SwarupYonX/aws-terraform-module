# --- Customer Gateways ---

resource "aws_customer_gateway" "this" {
  for_each = { for cgw in var.settings.customer_gateways : cgw.name => cgw }

  bgp_asn    = each.value.bgp_asn
  ip_address = each.value.ip_address
  type       = each.value.type

  tags = merge(var.settings.tags, {
    Name = each.value.name
  })
}
