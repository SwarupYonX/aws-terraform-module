# --- AppSync GraphQL API ---

resource "aws_appsync_graphql_api" "this" {
  name                = var.settings.name
  authentication_type = var.settings.authentication_type
  schema              = var.settings.schema
  xray_enabled        = var.settings.xray_enabled

  dynamic "additional_authentication_provider" {
    for_each = var.settings.additional_auth_providers
    content {
      authentication_type = additional_authentication_provider.value.type
      dynamic "user_pool_config" {
        for_each = additional_authentication_provider.value.type == "AMAZON_COGNITO_USER_POOLS" ? [1] : []
        content {
          user_pool_id = additional_authentication_provider.value.user_pool_id
        }
      }
    }
  }

  dynamic "log_config" {
    for_each = var.settings.log_config != null ? [var.settings.log_config] : []
    content {
      cloudwatch_logs_role_arn = log_config.value.role_arn
      field_log_level          = log_config.value.field_log_level
    }
  }

  tags = var.settings.tags
}

# --- Data Sources ---

resource "aws_appsync_datasource" "this" {
  for_each = { for ds in var.settings.datasources : ds.name => ds }

  api_id           = aws_appsync_graphql_api.this.id
  name             = each.value.name
  type             = each.value.type
  service_role_arn = each.value.service_role_arn

  dynamic "dynamodb_config" {
    for_each = each.value.type == "AMAZON_DYNAMODB" ? [1] : []
    content {
      table_name = each.value.table_name
      region     = each.value.region
    }
  }

  dynamic "lambda_config" {
    for_each = each.value.type == "AWS_LAMBDA" ? [1] : []
    content {
      function_arn = each.value.lambda_function_arn
    }
  }

  dynamic "http_config" {
    for_each = each.value.type == "HTTP" ? [1] : []
    content {
      endpoint = each.value.http_endpoint
    }
  }
}

# --- Resolvers ---

resource "aws_appsync_resolver" "this" {
  for_each = { for r in var.settings.resolvers : "${r.type}-${r.field}" => r }

  api_id      = aws_appsync_graphql_api.this.id
  type        = each.value.type
  field       = each.value.field
  data_source = aws_appsync_datasource.this[each.value.datasource_name].name

  request_template  = each.value.request_template
  response_template = each.value.response_template
  kind              = each.value.kind
}
