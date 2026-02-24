output "file_system_id" {
  description = "The ID of the EFS file system"
  value       = aws_efs_file_system.this.id
}

output "file_system_arn" {
  description = "The ARN of the EFS file system"
  value       = aws_efs_file_system.this.arn
}

output "file_system_dns_name" {
  description = "The DNS name of the EFS file system"
  value       = aws_efs_file_system.this.dns_name
}

output "mount_target_ids" {
  description = "Map of subnet IDs to mount target IDs"
  value       = { for subnet, mt in aws_efs_mount_target.this : subnet => mt.id }
}

output "access_point_ids" {
  description = "Map of access point names to their IDs"
  value       = { for name, ap in aws_efs_access_point.this : name => ap.id }
}
