variable "settings" {
  description = "Atlantis (Terraform CI/CD) ECS Fargate configuration."
  type = object({
    name               = string
    atlantis_image     = optional(string, "ghcr.io/runatlantis/atlantis:latest")
    atlantis_port      = optional(number, 4141)
    atlantis_url       = string
    repo_allowlist     = string
    region             = string
    cpu                = optional(string, "512")
    memory             = optional(string, "1024")
    execution_role_arn = string
    task_role_arn      = string
    subnet_ids         = list(string)
    security_group_ids = optional(list(string), [])
    assign_public_ip   = optional(bool, false)
    target_group_arn   = optional(string, null)
    log_retention_days = optional(number, 14)
    extra_environment = optional(list(object({ name = string, value = string })), [])
    secrets           = optional(list(object({ name = string, valueFrom = string })), [])
    tags              = optional(map(string), {})
  })
}
