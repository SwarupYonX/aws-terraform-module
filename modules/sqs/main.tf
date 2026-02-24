# --- SQS Queue ---

resource "aws_sqs_queue" "this" {
  for_each = { for q in var.settings.queues : q.name => q }

  name                       = each.value.fifo_queue ? "${each.value.name}.fifo" : each.value.name
  visibility_timeout_seconds = each.value.visibility_timeout
  message_retention_seconds  = each.value.message_retention
  max_message_size           = each.value.max_message_size
  delay_seconds              = each.value.delay_seconds
  receive_wait_time_seconds  = each.value.receive_wait_time
  fifo_queue                 = each.value.fifo_queue
  content_based_deduplication = each.value.fifo_queue ? each.value.content_based_deduplication : null
  sqs_managed_sse_enabled    = each.value.kms_key_id == null ? true : null
  kms_master_key_id          = each.value.kms_key_id
  policy                     = each.value.policy

  redrive_policy = each.value.create_dlq ? jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[each.key].arn
    maxReceiveCount     = each.value.max_receive_count
  }) : each.value.redrive_policy

  tags = merge(var.settings.tags, each.value.tags)
}

# --- Dead Letter Queues ---

resource "aws_sqs_queue" "dlq" {
  for_each = { for q in var.settings.queues : q.name => q if q.create_dlq }

  name                      = each.value.fifo_queue ? "${each.value.name}-dlq.fifo" : "${each.value.name}-dlq"
  fifo_queue                = each.value.fifo_queue
  message_retention_seconds = each.value.dlq_message_retention
  sqs_managed_sse_enabled   = each.value.kms_key_id == null ? true : null
  kms_master_key_id         = each.value.kms_key_id

  tags = merge(var.settings.tags, each.value.tags)
}

# --- Queue Policy ---

resource "aws_sqs_queue_redrive_allow_policy" "this" {
  for_each = { for q in var.settings.queues : q.name => q if q.create_dlq }

  queue_url = aws_sqs_queue.dlq[each.key].id

  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.this[each.key].arn]
  })
}
