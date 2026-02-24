output "key_pair_ids" {
  description = "Map of key pair names to their IDs"
  value       = { for name, kp in aws_key_pair.this : name => kp.key_pair_id }
}

output "key_pair_names" {
  description = "Map of key pair names"
  value       = { for name, kp in aws_key_pair.this : name => kp.key_name }
}
