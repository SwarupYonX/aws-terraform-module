output "cluster_id" {
  description = "The ID of the ECS cluster"
  value       = aws_ecs_cluster.this.id
}

output "cluster_arn" {
  description = "The ARN of the ECS cluster"
  value       = aws_ecs_cluster.this.arn
}

output "cluster_name" {
  description = "The name of the ECS cluster"
  value       = aws_ecs_cluster.this.name
}

output "service_ids" {
  description = "Map of service names to their IDs"
  value       = { for name, svc in aws_ecs_service.this : name => svc.id }
}

output "task_definition_arns" {
  description = "Map of service names to their task definition ARNs"
  value       = { for name, td in aws_ecs_task_definition.this : name => td.arn }
}
