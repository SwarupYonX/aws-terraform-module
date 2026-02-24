variable "settings" {
  description = "VPC configuration settings."
  type = object({
    name       = string
    cidr_block = string
    subnets = list(object({
      name              = string
      cidr_block        = string
      availability_zone = string
    }))
    create_db_subnet_group = optional(bool, true)
    security_groups = optional(list(object({
      name        = string
      description = string
      ingress_rules = optional(list(object({
        description     = string
        from_port       = number
        to_port         = number
        protocol        = string
        cidr_blocks     = optional(list(string))
        security_groups = optional(list(string))
        self            = optional(bool)
      })), [])
      egress_rules = optional(list(object({
        description = string
        from_port   = number
        to_port     = number
        protocol    = string
        cidr_blocks = optional(list(string))
      })), [])
    })), [])
    tags = optional(map(string), {})
  })
}
