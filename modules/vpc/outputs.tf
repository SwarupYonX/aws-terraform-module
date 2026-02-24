output "id" {
  description = "The ID of the VPC"
  value       = aws_vpc.this.id
}

output "cidr_block" {
  description = "The CIDR block of the VPC"
  value       = aws_vpc.this.cidr_block
}

output "subnet_ids" {
  description = "Map of subnet names to their IDs"
  value       = { for name, subnet in aws_subnet.this : name => subnet.id }
}

output "db_subnet_group_name" {
  description = "The name of the DB subnet group"
  value       = try(aws_db_subnet_group.this[0].name, null)
}

output "security_group_ids" {
  description = "Map of security group names to their IDs"
  value       = { for name, sg in aws_security_group.this : name => sg.id }
}
