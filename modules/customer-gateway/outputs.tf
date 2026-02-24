output "customer_gateway_ids" {
  description = "Map of customer gateway names to their IDs"
  value       = { for name, cgw in aws_customer_gateway.this : name => cgw.id }
}
