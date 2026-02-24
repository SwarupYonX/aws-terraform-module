output "security_group_ids" {
  description = "Map of security group names to their IDs"
  value       = { for name, sg in aws_security_group.this : name => sg.id }
}

output "security_group_arns" {
  description = "Map of security group names to their ARNs"
  value       = { for name, sg in aws_security_group.this : name => sg.arn }
}
