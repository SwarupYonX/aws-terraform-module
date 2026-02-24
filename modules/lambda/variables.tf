variable "settings" {
  description = "Lambda function configuration."
  type = object({
    function_name = string
    description   = optional(string, "Focus Five API Lambda")
    role_name     = string

    runtime     = optional(string, "nodejs20.x")
    handler     = optional(string, "index.handler")
    memory_size = optional(number, 256)
    timeout     = optional(number, 30)

    # Deployment package — placeholder, overridden by CI/CD
    filename         = optional(string, null)
    source_code_hash = optional(string, null)

    # Environment variables
    environment_variables = optional(map(string), {})

    # IAM policy targets
    rds_proxy_resource_arn = optional(string, null)
    secrets_arns           = optional(list(string), [])

    # Observability
    enable_xray        = optional(bool, true)
    log_retention_days = optional(number, 14)

    tags = optional(map(string), {})
  })
}
