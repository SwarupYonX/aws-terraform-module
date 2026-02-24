output "elb_id" {
  description = "The ID of the ELB"
  value       = aws_elb.this.id
}

output "elb_dns_name" {
  description = "The DNS name of the ELB"
  value       = aws_elb.this.dns_name
}

output "elb_zone_id" {
  description = "The canonical hosted zone ID of the ELB"
  value       = aws_elb.this.zone_id
}

output "elb_arn" {
  description = "The ARN of the ELB"
  value       = aws_elb.this.arn
}
