output "lambda_function_arn" { value = aws_lambda_function.this.arn }
output "lambda_function_name" { value = aws_lambda_function.this.function_name }
output "sns_topic_arn" { value = try(aws_sns_topic.this[0].arn, var.settings.sns_topic_arn) }
