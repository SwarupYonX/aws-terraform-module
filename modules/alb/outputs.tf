output "lb_arn" {
  description = "ARN of the load balancer"
  value       = aws_lb.this.arn
}

output "lb_dns_name" {
  description = "DNS name of the load balancer"
  value       = aws_lb.this.dns_name
}

output "lb_zone_id" {
  description = "Zone ID of the load balancer (for Route53 alias)"
  value       = aws_lb.this.zone_id
}

output "target_group_arns" {
  description = "Map of target group names to their ARNs"
  value       = { for name, tg in aws_lb_target_group.this : name => tg.arn }
}

output "listener_arns" {
  description = "Map of listener keys to their ARNs"
  value       = { for key, l in aws_lb_listener.this : key => l.arn }
}
