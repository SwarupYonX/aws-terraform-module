# --- Lambda Execution IAM Role ---

resource "aws_iam_role" "lambda" {
  name = var.settings.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = var.settings.tags
}

# CloudWatch Logs policy
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# RDS Proxy connect policy
resource "aws_iam_role_policy" "rds_connect" {
  count = var.settings.rds_proxy_resource_arn != null ? 1 : 0

  name = "${var.settings.function_name}-rds-connect"
  role = aws_iam_role.lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "rds-db:connect"
        Resource = var.settings.rds_proxy_resource_arn
      }
    ]
  })
}

# Secrets Manager read policy
resource "aws_iam_role_policy" "secrets_read" {
  count = length(var.settings.secrets_arns) > 0 ? 1 : 0

  name = "${var.settings.function_name}-secrets-read"
  role = aws_iam_role.lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = var.settings.secrets_arns
      }
    ]
  })
}

# X-Ray tracing policy
resource "aws_iam_role_policy_attachment" "xray" {
  count = var.settings.enable_xray ? 1 : 0

  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/AWSXRayDaemonWriteAccess"
}

# --- CloudWatch Log Group ---

resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.settings.function_name}"
  retention_in_days = var.settings.log_retention_days

  tags = var.settings.tags
}

# --- Lambda Function ---

resource "aws_lambda_function" "this" {
  function_name = var.settings.function_name
  description   = var.settings.description
  role          = aws_iam_role.lambda.arn

  runtime     = var.settings.runtime
  handler     = var.settings.handler
  memory_size = var.settings.memory_size
  timeout     = var.settings.timeout

  # Use a placeholder zip; actual code deployed via CI/CD
  filename         = var.settings.filename
  source_code_hash = var.settings.source_code_hash

  dynamic "environment" {
    for_each = length(var.settings.environment_variables) > 0 ? [1] : []
    content {
      variables = var.settings.environment_variables
    }
  }

  dynamic "tracing_config" {
    for_each = var.settings.enable_xray ? [1] : []
    content {
      mode = "Active"
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_basic,
    aws_cloudwatch_log_group.lambda,
  ]

  tags = var.settings.tags
}
