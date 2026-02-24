output "topic_arns" {
  description = "Map of topic names to their ARNs"
  value       = { for name, topic in aws_sns_topic.this : name => topic.arn }
}

output "subscription_arns" {
  description = "Map of subscription keys to their ARNs"
  value       = { for key, sub in aws_sns_topic_subscription.this : key => sub.arn }
}
