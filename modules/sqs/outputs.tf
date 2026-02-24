output "queue_arns" {
  description = "Map of queue names to their ARNs"
  value       = { for name, q in aws_sqs_queue.this : name => q.arn }
}

output "queue_urls" {
  description = "Map of queue names to their URLs"
  value       = { for name, q in aws_sqs_queue.this : name => q.url }
}

output "dlq_arns" {
  description = "Map of DLQ names to their ARNs"
  value       = { for name, q in aws_sqs_queue.dlq : name => q.arn }
}
