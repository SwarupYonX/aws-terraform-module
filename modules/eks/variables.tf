variable "settings" {
  description = "EKS cluster configuration."
  type = object({
    cluster_name    = string
    cluster_version = optional(string, "1.31")
    cluster_role_arn = string

    # Networking
    subnet_ids              = list(string)
    security_group_ids      = optional(list(string), [])
    endpoint_private_access = optional(bool, true)
    endpoint_public_access  = optional(bool, true)
    public_access_cidrs     = optional(list(string), ["0.0.0.0/0"])

    # Encryption
    kms_key_arn = optional(string, null)

    # Logging
    enabled_cluster_log_types  = optional(list(string), ["api", "audit", "authenticator"])
    cluster_log_retention_days = optional(number, 90)

    # IRSA
    enable_irsa = optional(bool, true)

    # Addons
    addons = optional(list(object({
      name                     = string
      version                  = optional(string, null)
      resolve_conflicts        = optional(string, "OVERWRITE")
      service_account_role_arn = optional(string, null)
    })), [])

    # Managed Node Groups
    managed_node_groups = optional(list(object({
      name            = string
      node_role_arn   = string
      instance_types  = optional(list(string), ["t3.medium"])
      capacity_type   = optional(string, "ON_DEMAND")
      ami_type        = optional(string, "AL2_x86_64")
      disk_size       = optional(number, 50)
      desired_size    = optional(number, 2)
      min_size        = optional(number, 1)
      max_size        = optional(number, 4)
      max_unavailable = optional(number, 1)
      subnet_ids      = optional(list(string), null)
      labels          = optional(map(string), {})
      taints = optional(list(object({
        key    = string
        value  = optional(string)
        effect = string
      })), [])
      tags = optional(map(string), {})
    })), [])

    # Fargate Profiles
    fargate_profiles = optional(list(object({
      name                   = string
      pod_execution_role_arn = string
      subnet_ids             = optional(list(string), null)
      selectors = list(object({
        namespace = string
        labels    = optional(map(string), {})
      }))
      tags = optional(map(string), {})
    })), [])

    # Access Entries
    access_entries = optional(list(object({
      principal_arn = string
      type          = optional(string, "STANDARD")
      policy_associations = optional(list(object({
        policy_arn = string
        access_scope = object({
          type       = string # cluster or namespace
          namespaces = optional(list(string), [])
        })
      })), [])
    })), [])

    tags = optional(map(string), {})
  })
}
