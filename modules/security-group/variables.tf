variable "settings" {
  description = "Security Group configuration."
  type = object({
    security_groups = list(object({
      name        = string
      description = string
      vpc_id      = string
      ingress_rules = optional(list(object({
        description      = string
        from_port        = number
        to_port          = number
        protocol         = string
        cidr_blocks      = optional(list(string))
        ipv6_cidr_blocks = optional(list(string))
        security_groups  = optional(list(string))
        self             = optional(bool)
        prefix_list_ids  = optional(list(string))
      })), [])
      egress_rules = optional(list(object({
        description      = string
        from_port        = number
        to_port          = number
        protocol         = string
        cidr_blocks      = optional(list(string))
        ipv6_cidr_blocks = optional(list(string))
        security_groups  = optional(list(string))
        prefix_list_ids  = optional(list(string))
      })), [])
    }))
    tags = optional(map(string), {})
  })
}
