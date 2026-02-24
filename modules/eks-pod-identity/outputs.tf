output "role_arns" {
  description = "Map of association names to role ARNs"
  value       = { for name, role in aws_iam_role.pod_identity : name => role.arn }
}

output "association_ids" {
  description = "Map of association names to their IDs"
  value       = { for name, assoc in aws_eks_pod_identity_association.this : name => assoc.id }
}
