output "api_id" {
  description = "The ID of the AppSync API"
  value       = aws_appsync_graphql_api.this.id
}

output "api_arn" {
  description = "The ARN of the AppSync API"
  value       = aws_appsync_graphql_api.this.arn
}

output "api_url" {
  description = "The URL of the AppSync GraphQL endpoint"
  value       = aws_appsync_graphql_api.this.uris["GRAPHQL"]
}
