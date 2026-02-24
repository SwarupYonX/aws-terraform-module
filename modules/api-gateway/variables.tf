variable "settings" {
  description = "API Gateway HTTP API configuration."
  type = object({
    name        = string
    description = optional(string, "Focus Five HTTP API")
    stage_name  = optional(string, "$default")

    # Lambda integration
    lambda_invoke_arn   = string
    lambda_function_name = string

    # CORS
    cors_configuration = optional(object({
      allow_origins     = optional(list(string), ["*"])
      allow_methods     = optional(list(string), ["GET", "POST", "PUT", "DELETE", "OPTIONS"])
      allow_headers     = optional(list(string), ["Content-Type", "Authorization"])
      expose_headers    = optional(list(string), [])
      max_age           = optional(number, 3600)
      allow_credentials = optional(bool, false)
    }))

    # Additional named routes (beyond $default)
    routes = optional(list(object({
      route_key = string
    })), [])

    # Access logging
    access_log_arn = optional(string, null)

    tags = optional(map(string), {})
  })
}
