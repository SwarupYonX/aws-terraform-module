output "cluster_id" {
  description = "The ID of the Aurora cluster"
  value       = aws_rds_cluster.this.id
}

output "cluster_arn" {
  description = "The ARN of the Aurora cluster"
  value       = aws_rds_cluster.this.arn
}

output "cluster_endpoint" {
  description = "The cluster writer endpoint"
  value       = aws_rds_cluster.this.endpoint
}

output "reader_endpoint" {
  description = "The cluster reader endpoint"
  value       = aws_rds_cluster.this.reader_endpoint
}

output "cluster_port" {
  description = "The port of the Aurora cluster"
  value       = aws_rds_cluster.this.port
}

output "instance_endpoints" {
  description = "Map of instance identifiers to their endpoints"
  value       = { for id, inst in aws_rds_cluster_instance.this : id => inst.endpoint }
}
