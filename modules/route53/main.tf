# --- Route53 Hosted Zones ---

resource "aws_route53_zone" "this" {
  for_each = { for zone in var.settings.zones : zone.name => zone }

  name    = each.value.name
  comment = each.value.comment

  dynamic "vpc" {
    for_each = each.value.vpc_ids
    content {
      vpc_id = vpc.value
    }
  }

  force_destroy = each.value.force_destroy

  tags = merge(var.settings.tags, each.value.tags)
}

# --- Route53 Records ---

resource "aws_route53_record" "this" {
  for_each = { for rec in var.settings.records : "${rec.zone_name}-${rec.name}-${rec.type}" => rec }

  zone_id = each.value.zone_id != null ? each.value.zone_id : aws_route53_zone.this[each.value.zone_name].zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = each.value.alias == null ? each.value.ttl : null
  records = each.value.alias == null ? each.value.records : null

  dynamic "alias" {
    for_each = each.value.alias != null ? [each.value.alias] : []
    content {
      name                   = alias.value.name
      zone_id                = alias.value.zone_id
      evaluate_target_health = alias.value.evaluate_target_health
    }
  }
}

# --- Route53 Delegation Sets ---

resource "aws_route53_delegation_set" "this" {
  for_each = { for ds in var.settings.delegation_sets : ds.reference_name => ds }

  reference_name = each.value.reference_name
}
