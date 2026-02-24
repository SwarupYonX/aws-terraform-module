variable "settings" {
  description = "VPN Gateway configuration."
  type = object({
    name            = string
    vpc_id          = string
    amazon_side_asn = optional(number, 64512)

    vpn_connections = optional(list(object({
      name                  = string
      customer_gateway_id   = string
      type                  = optional(string, "ipsec.1")
      static_routes_only    = optional(bool, true)
      static_routes         = optional(list(string), [])
      tunnel1_preshared_key = optional(string, null)
      tunnel2_preshared_key = optional(string, null)
    })), [])

    tags = optional(map(string), {})
  })
}
