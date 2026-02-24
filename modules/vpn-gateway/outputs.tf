output "vpn_gateway_id" {
  description = "The ID of the VPN Gateway"
  value       = aws_vpn_gateway.this.id
}

output "vpn_connection_ids" {
  description = "Map of VPN connection names to their IDs"
  value       = { for name, conn in aws_vpn_connection.this : name => conn.id }
}

output "vpn_connection_tunnel1_addresses" {
  description = "Map of VPN connection names to tunnel 1 outside IP"
  value       = { for name, conn in aws_vpn_connection.this : name => conn.tunnel1_address }
}

output "vpn_connection_tunnel2_addresses" {
  description = "Map of VPN connection names to tunnel 2 outside IP"
  value       = { for name, conn in aws_vpn_connection.this : name => conn.tunnel2_address }
}
