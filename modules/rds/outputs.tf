output "db_instance_id" {
  description = "The ID of the RDS instance"
  value       = aws_db_instance.this.id
}

output "db_instance_endpoint" {
  description = "The connection endpoint of the RDS instance"
  value       = aws_db_instance.this.endpoint
}

output "db_instance_arn" {
  description = "The ARN of the RDS instance"
  value       = aws_db_instance.this.arn
}

output "db_name" {
  description = "The name of the database"
  value       = aws_db_instance.this.db_name
}

output "rds_proxy_endpoint" {
  description = "The endpoint of the RDS Proxy"
  value       = try(aws_db_proxy.this[0].endpoint, null)
}

output "rds_proxy_arn" {
  description = "The ARN of the RDS Proxy"
  value       = try(aws_db_proxy.this[0].arn, null)
}

output "rds_proxy_role_arn" {
  description = "The ARN of the RDS Proxy IAM role"
  value       = try(aws_iam_role.rds_proxy[0].arn, null)
}
