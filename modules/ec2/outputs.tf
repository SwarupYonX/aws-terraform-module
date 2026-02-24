output "instance_ids" {
  description = "Map of instance names to their IDs"
  value       = { for name, inst in aws_instance.this : name => inst.id }
}

output "private_ips" {
  description = "Map of instance names to their private IPs"
  value       = { for name, inst in aws_instance.this : name => inst.private_ip }
}

output "public_ips" {
  description = "Map of instance names to their public IPs"
  value       = { for name, inst in aws_instance.this : name => inst.public_ip }
}

output "eip_public_ips" {
  description = "Map of instance names to their Elastic IP addresses"
  value       = { for name, eip in aws_eip.this : name => eip.public_ip }
}
