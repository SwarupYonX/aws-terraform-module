output "log_group_arns" {
  description = "Map of log group names to their ARNs"
  value       = { for name, lg in aws_cloudwatch_log_group.this : name => lg.arn }
}

output "log_group_names" {
  description = "Map of log group names"
  value       = { for name, lg in aws_cloudwatch_log_group.this : name => lg.name }
}

output "alarm_arns" {
  description = "Map of alarm names to their ARNs"
  value       = { for name, alarm in aws_cloudwatch_metric_alarm.this : name => alarm.arn }
}
