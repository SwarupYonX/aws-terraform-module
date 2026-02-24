output "replication_instance_arn" { value = aws_dms_replication_instance.this.replication_instance_arn }
output "endpoint_arns" { value = { for id, ep in aws_dms_endpoint.source : id => ep.endpoint_arn } }
output "task_arns" { value = { for id, task in aws_dms_replication_task.this : id => task.replication_task_arn } }
