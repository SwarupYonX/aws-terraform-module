variable "settings" {
  description = "Network Firewall configuration."
  type = object({
    name                                = string
    vpc_id                              = string
    subnet_ids                          = list(string)
    delete_protection                   = optional(bool, false)
    policy_change_protection            = optional(bool, false)
    subnet_change_protection            = optional(bool, false)
    stateless_default_actions           = optional(list(string), ["aws:forward_to_sfe"])
    stateless_fragment_default_actions  = optional(list(string), ["aws:forward_to_sfe"])
    stateful_rule_groups = optional(list(object({
      name         = string
      capacity     = number
      rules_string = string # Suricata rules
    })), [])
    stateless_rule_groups = optional(list(object({
      name     = string
      capacity = number
      rules = optional(list(object({
        priority         = number
        actions          = list(string)
        source_cidr      = string
        destination_cidr = string
      })), [])
    })), [])
    tags = optional(map(string), {})
  })
}
