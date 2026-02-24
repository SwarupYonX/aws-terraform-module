variable "settings" {
  description = "AppSync configuration."
  type = object({
    name                = string
    authentication_type = optional(string, "API_KEY")
    schema              = string
    xray_enabled        = optional(bool, false)

    additional_auth_providers = optional(list(object({
      type         = string
      user_pool_id = optional(string, null)
    })), [])

    log_config = optional(object({
      role_arn        = string
      field_log_level = optional(string, "ERROR")
    }))

    datasources = optional(list(object({
      name                = string
      type                = string # AMAZON_DYNAMODB, AWS_LAMBDA, HTTP, NONE
      service_role_arn    = optional(string, null)
      table_name          = optional(string, null)
      region              = optional(string, null)
      lambda_function_arn = optional(string, null)
      http_endpoint       = optional(string, null)
    })), [])

    resolvers = optional(list(object({
      type              = string # Query, Mutation, Subscription
      field             = string
      datasource_name   = string
      request_template  = optional(string, null)
      response_template = optional(string, null)
      kind              = optional(string, "UNIT")
    })), [])

    tags = optional(map(string), {})
  })
}
