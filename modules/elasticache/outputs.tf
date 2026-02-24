output "replication_group_id" {
  description = "ID of the Redis replication group"
  value       = try(aws_elasticache_replication_group.this[0].id, null)
}

output "primary_endpoint" {
  description = "Primary endpoint of the Redis replication group"
  value       = try(aws_elasticache_replication_group.this[0].primary_endpoint_address, null)
}

output "reader_endpoint" {
  description = "Reader endpoint of the Redis replication group"
  value       = try(aws_elasticache_replication_group.this[0].reader_endpoint_address, null)
}

output "memcached_endpoint" {
  description = "Configuration endpoint of the Memcached cluster"
  value       = try(aws_elasticache_cluster.this[0].configuration_endpoint, null)
}

output "port" {
  description = "Port of the cache cluster"
  value       = var.settings.port
}
