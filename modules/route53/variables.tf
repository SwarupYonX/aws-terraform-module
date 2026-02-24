variable "settings" {
  description = "Route53 DNS configuration."
  type = object({
    zones = optional(list(object({
      name          = string
      comment       = optional(string, "")
      vpc_ids       = optional(list(string), []) # Private zone if VPCs specified
      force_destroy = optional(bool, false)
      tags          = optional(map(string), {})
    })), [])

    records = optional(list(object({
      zone_name = optional(string, null) # Reference to zone created above
      zone_id   = optional(string, null) # Or provide existing zone ID
      name      = string
      type      = string # A, AAAA, CNAME, MX, TXT, etc.
      ttl       = optional(number, 300)
      records   = optional(list(string), null)
      alias = optional(object({
        name                   = string
        zone_id                = string
        evaluate_target_health = optional(bool, true)
      }))
    })), [])

    delegation_sets = optional(list(object({
      reference_name = string
    })), [])

    tags = optional(map(string), {})
  })
}
