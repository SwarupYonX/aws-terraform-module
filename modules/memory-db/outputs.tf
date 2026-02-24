output "cluster_id" {
  description = "The ID of the MemoryDB cluster"
  value       = aws_memorydb_cluster.this.id
}

output "cluster_arn" {
  description = "The ARN of the MemoryDB cluster"
  value       = aws_memorydb_cluster.this.arn
}

output "cluster_endpoint" {
  description = "The cluster endpoint address and port"
  value = {
    address = aws_memorydb_cluster.this.cluster_endpoint[0].address
    port    = aws_memorydb_cluster.this.cluster_endpoint[0].port
  }
}
