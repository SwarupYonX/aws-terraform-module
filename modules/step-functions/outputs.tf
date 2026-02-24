output "state_machine_arns" {
  description = "Map of state machine names to their ARNs"
  value       = { for name, sm in aws_sfn_state_machine.this : name => sm.arn }
}

output "role_arns" {
  description = "Map of state machine names to their IAM role ARNs"
  value       = { for name, role in aws_iam_role.this : name => role.arn }
}
