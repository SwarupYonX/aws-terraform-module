output "event_bus_arns" {
  description = "Map of event bus names to their ARNs"
  value       = { for name, bus in aws_cloudwatch_event_bus.this : name => bus.arn }
}

output "rule_arns" {
  description = "Map of rule names to their ARNs"
  value       = { for name, rule in aws_cloudwatch_event_rule.this : name => rule.arn }
}
