variable "settings" {
  description = "AWS Batch configuration."
  type = object({
    compute_environments = optional(list(object({
      name               = string
      state              = optional(string, "ENABLED")
      service_role       = string
      compute_type       = optional(string, "FARGATE")
      max_vcpus          = optional(number, 16)
      min_vcpus          = optional(number, 0)
      desired_vcpus      = optional(number, 0)
      instance_types     = optional(list(string), ["optimal"])
      subnet_ids         = list(string)
      security_group_ids = optional(list(string), [])
      instance_role      = optional(string, null)
    })), [])
    job_queues = optional(list(object({
      name                     = string
      state                    = optional(string, "ENABLED")
      priority                 = optional(number, 1)
      compute_environment_name = string
    })), [])
    job_definitions = optional(list(object({
      name                  = string
      type                  = optional(string, "container")
      container_properties  = string # JSON
      platform_capabilities = optional(list(string), ["FARGATE"])
    })), [])
    tags = optional(map(string), {})
  })
}
