output "role_arns" {
  description = "Map of role names to their ARNs"
  value       = { for name, role in aws_iam_role.this : name => role.arn }
}

output "role_names" {
  description = "Map of role names to their names"
  value       = { for name, role in aws_iam_role.this : name => role.name }
}

output "instance_profile_arns" {
  description = "Map of instance profile names to their ARNs"
  value       = { for name, profile in aws_iam_instance_profile.this : name => profile.arn }
}

output "policy_arns" {
  description = "Map of policy names to their ARNs"
  value       = { for name, pol in aws_iam_policy.this : name => pol.arn }
}

output "user_arns" {
  description = "Map of user names to their ARNs"
  value       = { for name, user in aws_iam_user.this : name => user.arn }
}

output "group_arns" {
  description = "Map of group names to their ARNs"
  value       = { for name, grp in aws_iam_group.this : name => grp.arn }
}

output "oidc_provider_arns" {
  description = "Map of OIDC provider URLs to their ARNs"
  value       = { for url, provider in aws_iam_openid_connect_provider.this : url => provider.arn }
}
