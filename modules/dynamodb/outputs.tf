output "table_arns" {
  description = "Map of table names to their ARNs"
  value       = { for name, tbl in aws_dynamodb_table.this : name => tbl.arn }
}

output "table_ids" {
  description = "Map of table names to their IDs"
  value       = { for name, tbl in aws_dynamodb_table.this : name => tbl.id }
}

output "table_stream_arns" {
  description = "Map of table names to their stream ARNs"
  value       = { for name, tbl in aws_dynamodb_table.this : name => tbl.stream_arn if tbl.stream_arn != null }
}
