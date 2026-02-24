output "compute_environment_arns" { value = { for name, ce in aws_batch_compute_environment.this : name => ce.arn } }
output "job_queue_arns" { value = { for name, jq in aws_batch_job_queue.this : name => jq.arn } }
output "job_definition_arns" { value = { for name, jd in aws_batch_job_definition.this : name => jd.arn } }
