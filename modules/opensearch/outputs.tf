output "domain_id" {
  description = "The ID of the OpenSearch domain"
  value       = aws_opensearch_domain.this.domain_id
}

output "domain_arn" {
  description = "The ARN of the OpenSearch domain"
  value       = aws_opensearch_domain.this.arn
}

output "domain_endpoint" {
  description = "The domain endpoint URL"
  value       = aws_opensearch_domain.this.endpoint
}

output "dashboard_endpoint" {
  description = "The Dashboards endpoint URL"
  value       = aws_opensearch_domain.this.dashboard_endpoint
}
