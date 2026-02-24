variable "settings" {
  description = "EKS Pod Identity configuration."
  type = object({
    associations = list(object({
      name            = string
      role_name       = string
      cluster_name    = string
      namespace       = string
      service_account = string
      policy_arns     = list(string)
      tags            = optional(map(string), {})
    }))
    tags = optional(map(string), {})
  })
}
