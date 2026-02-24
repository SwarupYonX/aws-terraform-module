variable "settings" {
  description = "Customer Gateway configuration."
  type = object({
    customer_gateways = list(object({
      name       = string
      bgp_asn    = number
      ip_address = string
      type       = optional(string, "ipsec.1")
    }))
    tags = optional(map(string), {})
  })
}
