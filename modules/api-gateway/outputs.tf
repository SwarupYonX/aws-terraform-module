output "api_id" {
  description = "The ID of the HTTP API"
  value       = aws_apigatewayv2_api.this.id
}

output "api_endpoint" {
  description = "The default endpoint URL of the HTTP API"
  value       = aws_apigatewayv2_api.this.api_endpoint
}

output "execution_arn" {
  description = "The execution ARN of the HTTP API"
  value       = aws_apigatewayv2_api.this.execution_arn
}

output "stage_invoke_url" {
  description = "The invoke URL for the stage"
  value       = aws_apigatewayv2_stage.this.invoke_url
}
