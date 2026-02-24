output "cluster_arn" { value = aws_ecs_cluster.atlantis.arn }
output "service_name" { value = aws_ecs_service.atlantis.name }
output "task_definition_arn" { value = aws_ecs_task_definition.atlantis.arn }
output "log_group_name" { value = aws_cloudwatch_log_group.atlantis.name }
