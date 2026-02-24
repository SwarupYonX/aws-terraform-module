variable "settings" {
  description = "IAM configuration for roles, policies, users, groups, and OIDC providers."
  type = object({
    # IAM Roles
    roles = optional(list(object({
      name        = string
      description = optional(string, "")
      path        = optional(string, "/")
      trusted_principals = list(object({
        type        = string # "Service" or "AWS"
        identifiers = list(string)
        conditions = optional(list(object({
          test     = string
          variable = string
          values   = list(string)
        })))
      }))
      managed_policy_arns     = optional(list(string), [])
      inline_policies = optional(list(object({
        name   = string
        policy = string
      })), [])
      create_instance_profile = optional(bool, false)
      max_session_duration    = optional(number, 3600)
      tags                    = optional(map(string), {})
    })), [])

    # IAM Policies
    policies = optional(list(object({
      name        = string
      description = optional(string, "")
      path        = optional(string, "/")
      policy      = string # JSON policy document
      tags        = optional(map(string), {})
    })), [])

    # IAM Users
    users = optional(list(object({
      name          = string
      path          = optional(string, "/")
      force_destroy = optional(bool, false)
      groups        = optional(list(string), [])
      tags          = optional(map(string), {})
    })), [])

    # IAM Groups
    groups = optional(list(object({
      name       = string
      path       = optional(string, "/")
      policy_arns = optional(list(string), [])
    })), [])

    # OIDC Providers
    oidc_providers = optional(list(object({
      url             = string
      client_id_list  = list(string)
      thumbprint_list = optional(list(string), [])
    })), [])

    # Account Password Policy
    account_password_policy = optional(object({
      minimum_password_length        = optional(number, 14)
      require_lowercase              = optional(bool, true)
      require_uppercase              = optional(bool, true)
      require_numbers                = optional(bool, true)
      require_symbols                = optional(bool, true)
      max_password_age               = optional(number, 90)
      password_reuse_prevention      = optional(number, 5)
      allow_users_to_change_password = optional(bool, true)
    }))

    tags = optional(map(string), {})
  })
}
