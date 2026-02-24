variable "settings" {
  description = "Amazon Managed Grafana configuration."
  type = object({
    name                     = string
    account_access_type      = optional(string, "CURRENT_ACCOUNT")
    authentication_providers = optional(list(string), ["AWS_SSO"])
    permission_type          = optional(string, "SERVICE_MANAGED")
    role_arn                 = string
    data_sources             = optional(list(string), ["CLOUDWATCH", "PROMETHEUS"])
    role_associations = optional(list(object({
      role     = string # ADMIN, EDITOR, VIEWER
      user_ids = list(string)
    })), [])
    tags = optional(map(string), {})
  })
}
