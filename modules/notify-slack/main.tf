# Slack notification Lambda (sends SNS/CloudWatch alerts to Slack)

resource "aws_sns_topic" "this" {
  count = var.settings.create_sns_topic ? 1 : 0
  name  = "${var.settings.name}-topic"
  tags  = var.settings.tags
}

resource "aws_lambda_function" "this" {
  function_name = var.settings.name
  handler       = "notify_slack.lambda_handler"
  runtime       = "python3.12"
  role          = aws_iam_role.this.arn
  timeout       = 30
  filename      = var.settings.lambda_zip_path
  environment {
    variables = {
      SLACK_WEBHOOK_URL = var.settings.slack_webhook_url
      SLACK_CHANNEL     = var.settings.slack_channel
      SLACK_USERNAME    = var.settings.slack_username
      SLACK_EMOJI       = var.settings.slack_emoji
    }
  }
  tags = var.settings.tags
}

resource "aws_iam_role" "this" {
  name = "${var.settings.name}-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { Service = "lambda.amazonaws.com" } }]
  })
  tags = var.settings.tags
}

resource "aws_iam_role_policy_attachment" "basic" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_sns_topic_subscription" "this" {
  topic_arn = var.settings.create_sns_topic ? aws_sns_topic.this[0].arn : var.settings.sns_topic_arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.this.arn
}

resource "aws_lambda_permission" "this" {
  statement_id  = "AllowSNSInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = var.settings.create_sns_topic ? aws_sns_topic.this[0].arn : var.settings.sns_topic_arn
}
