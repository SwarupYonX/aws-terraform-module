# --- SNS Topic ---

resource "aws_sns_topic" "this" {
  for_each = { for topic in var.settings.topics : topic.name => topic }

  name         = each.value.name
  display_name = each.value.display_name
  kms_master_key_id = each.value.kms_key_id
  fifo_topic   = each.value.fifo_topic
  content_based_deduplication = each.value.fifo_topic ? each.value.content_based_deduplication : null
  policy       = each.value.policy
  delivery_policy = each.value.delivery_policy

  tags = merge(var.settings.tags, each.value.tags)
}

# --- SNS Subscriptions ---

resource "aws_sns_topic_subscription" "this" {
  for_each = { for sub in var.settings.subscriptions : "${sub.topic_name}-${sub.protocol}-${md5(sub.endpoint)}" => sub }

  topic_arn            = aws_sns_topic.this[each.value.topic_name].arn
  protocol             = each.value.protocol
  endpoint             = each.value.endpoint
  raw_message_delivery = each.value.raw_message_delivery
  filter_policy        = each.value.filter_policy
  filter_policy_scope  = each.value.filter_policy_scope
}
