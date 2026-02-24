output "key_arns" {
  description = "Map of key aliases to their ARNs"
  value       = { for alias, key in aws_kms_key.this : alias => key.arn }
}

output "key_ids" {
  description = "Map of key aliases to their key IDs"
  value       = { for alias, key in aws_kms_key.this : alias => key.key_id }
}

output "alias_arns" {
  description = "Map of key aliases to their alias ARNs"
  value       = { for alias, a in aws_kms_alias.this : alias => a.arn }
}
