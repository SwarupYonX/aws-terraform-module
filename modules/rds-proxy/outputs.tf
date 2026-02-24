output "proxy_id" {
  description = "The ID of the RDS Proxy"
  value       = aws_db_proxy.this.id
}

output "proxy_arn" {
  description = "The ARN of the RDS Proxy"
  value       = aws_db_proxy.this.arn
}

output "proxy_endpoint" {
  description = "The endpoint of the RDS Proxy"
  value       = aws_db_proxy.this.endpoint
}

output "endpoint_ids" {
  description = "Map of proxy endpoint names to their IDs"
  value       = { for name, ep in aws_db_proxy_endpoint.this : name => ep.id }
}
