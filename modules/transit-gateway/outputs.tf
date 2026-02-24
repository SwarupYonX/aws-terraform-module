output "transit_gateway_id" {
  description = "The ID of the Transit Gateway"
  value       = aws_ec2_transit_gateway.this.id
}

output "transit_gateway_arn" {
  description = "The ARN of the Transit Gateway"
  value       = aws_ec2_transit_gateway.this.arn
}

output "vpc_attachment_ids" {
  description = "Map of VPC attachment names to their IDs"
  value       = { for name, att in aws_ec2_transit_gateway_vpc_attachment.this : name => att.id }
}

output "route_table_ids" {
  description = "Map of route table names to their IDs"
  value       = { for name, rt in aws_ec2_transit_gateway_route_table.this : name => rt.id }
}
