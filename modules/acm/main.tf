# --- ACM Certificate ---

resource "aws_acm_certificate" "this" {
  for_each = { for cert in var.settings.certificates : cert.domain_name => cert }

  domain_name               = each.value.domain_name
  subject_alternative_names = each.value.subject_alternative_names
  validation_method         = each.value.validation_method

  dynamic "validation_option" {
    for_each = each.value.validation_option != null ? [each.value.validation_option] : []
    content {
      domain_name       = validation_option.value.domain_name
      validation_domain = validation_option.value.validation_domain
    }
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(var.settings.tags, each.value.tags)
}

# --- DNS Validation Records (when Route53 zone ID is provided) ---

resource "aws_route53_record" "validation" {
  for_each = {
    for pair in flatten([
      for cert in var.settings.certificates : [
        for dvo in aws_acm_certificate.this[cert.domain_name].domain_validation_options : {
          key     = "${cert.domain_name}-${dvo.domain_name}"
          zone_id = cert.route53_zone_id
          name    = dvo.resource_record_name
          type    = dvo.resource_record_type
          record  = dvo.resource_record_value
        }
      ] if cert.route53_zone_id != null
    ]) : pair.key => pair
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = each.value.zone_id
}

# --- Certificate Validation ---

resource "aws_acm_certificate_validation" "this" {
  for_each = {
    for cert in var.settings.certificates : cert.domain_name => cert
    if cert.route53_zone_id != null && cert.wait_for_validation
  }

  certificate_arn = aws_acm_certificate.this[each.key].arn
  validation_record_fqdns = [
    for dvo in aws_acm_certificate.this[each.key].domain_validation_options :
    aws_route53_record.validation["${each.key}-${dvo.domain_name}"].fqdn
  ]
}
