output "certificate_arns" {
  description = "Map of domain names to certificate ARNs"
  value       = { for domain, cert in aws_acm_certificate.this : domain => cert.arn }
}

output "certificate_domains" {
  description = "Map of domain names to certificate domain names"
  value       = { for domain, cert in aws_acm_certificate.this : domain => cert.domain_name }
}

output "validation_record_fqdns" {
  description = "Map of certificate validations to their FQDNs"
  value = {
    for domain, validation in aws_acm_certificate_validation.this :
    domain => validation.validation_record_fqdns
  }
}
