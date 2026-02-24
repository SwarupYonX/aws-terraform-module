variable "settings" {
  description = "ACM Certificate configuration."
  type = object({
    certificates = list(object({
      domain_name               = string
      subject_alternative_names = optional(list(string), [])
      validation_method         = optional(string, "DNS")
      route53_zone_id           = optional(string, null)
      wait_for_validation       = optional(bool, true)
      validation_option = optional(object({
        domain_name       = string
        validation_domain = string
      }))
      tags = optional(map(string), {})
    }))
    tags = optional(map(string), {})
  })
}
