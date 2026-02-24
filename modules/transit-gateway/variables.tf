variable "settings" {
  description = "Transit Gateway configuration."
  type = object({
    name                            = string
    description                     = optional(string, "")
    amazon_side_asn                 = optional(number, 64512)
    auto_accept_shared_attachments  = optional(string, "disable")
    default_route_table_association = optional(string, "enable")
    default_route_table_propagation = optional(string, "enable")
    dns_support                     = optional(string, "enable")
    vpn_ecmp_support                = optional(string, "enable")

    vpc_attachments = optional(list(object({
      name                    = string
      vpc_id                  = string
      subnet_ids              = list(string)
      dns_support             = optional(string, "enable")
      ipv6_support            = optional(string, "disable")
      route_table_association = optional(bool, true)
      route_table_propagation = optional(bool, true)
    })), [])

    route_tables = optional(list(object({
      name = string
    })), [])

    routes = optional(list(object({
      route_table_name = string
      destination_cidr = string
      attachment_name  = optional(string, null)
      blackhole        = optional(bool, false)
    })), [])

    share_transit_gateway       = optional(bool, false)
    allow_external_principals   = optional(bool, false)

    tags = optional(map(string), {})
  })
}
