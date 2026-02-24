# --- HTTP API ---

resource "aws_apigatewayv2_api" "this" {
  name          = var.settings.name
  protocol_type = "HTTP"
  description   = var.settings.description

  dynamic "cors_configuration" {
    for_each = var.settings.cors_configuration != null ? [var.settings.cors_configuration] : []
    content {
      allow_origins     = cors_configuration.value.allow_origins
      allow_methods     = cors_configuration.value.allow_methods
      allow_headers     = cors_configuration.value.allow_headers
      expose_headers    = cors_configuration.value.expose_headers
      max_age           = cors_configuration.value.max_age
      allow_credentials = cors_configuration.value.allow_credentials
    }
  }

  tags = var.settings.tags
}

# --- Stage ---

resource "aws_apigatewayv2_stage" "this" {
  api_id      = aws_apigatewayv2_api.this.id
  name        = var.settings.stage_name
  auto_deploy = true

  dynamic "access_log_settings" {
    for_each = var.settings.access_log_arn != null ? [1] : []
    content {
      destination_arn = var.settings.access_log_arn
      format = jsonencode({
        requestId      = "$context.requestId"
        ip             = "$context.identity.sourceIp"
        httpMethod     = "$context.httpMethod"
        routeKey       = "$context.routeKey"
        path           = "$context.path"
        status         = "$context.status"
        protocol       = "$context.protocol"
        responseLength = "$context.responseLength"
        requestTime    = "$context.requestTime"
        integrationLatency = "$context.integrationLatency"
      })
    }
  }

  tags = var.settings.tags
}

# --- Lambda Integration ---

resource "aws_apigatewayv2_integration" "lambda" {
  api_id             = aws_apigatewayv2_api.this.id
  integration_type   = "AWS_PROXY"
  integration_uri    = var.settings.lambda_invoke_arn
  integration_method = "POST"
  payload_format_version = "2.0"
}

# --- Default Route ---

resource "aws_apigatewayv2_route" "default" {
  api_id    = aws_apigatewayv2_api.this.id
  route_key = "$default"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

# --- Additional Routes ---

resource "aws_apigatewayv2_route" "this" {
  for_each = { for route in var.settings.routes : route.route_key => route }

  api_id    = aws_apigatewayv2_api.this.id
  route_key = each.value.route_key
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

# --- Lambda Permission for API Gateway ---

resource "aws_lambda_permission" "apigw" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = var.settings.lambda_function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.this.execution_arn}/*/*"
}
