output "zone_ids" {
  description = "Map of zone names to their zone IDs"
  value       = { for name, zone in aws_route53_zone.this : name => zone.zone_id }
}

output "zone_name_servers" {
  description = "Map of zone names to their name servers"
  value       = { for name, zone in aws_route53_zone.this : name => zone.name_servers }
}

output "record_fqdns" {
  description = "Map of record keys to their FQDNs"
  value       = { for key, rec in aws_route53_record.this : key => rec.fqdn }
}
