resource "aws_networkfirewall_firewall" "this" {
  name                = var.settings.name
  firewall_policy_arn = aws_networkfirewall_firewall_policy.this.arn
  vpc_id              = var.settings.vpc_id
  dynamic "subnet_mapping" {
    for_each = var.settings.subnet_ids
    content { subnet_id = subnet_mapping.value }
  }
  delete_protection                 = var.settings.delete_protection
  firewall_policy_change_protection = var.settings.policy_change_protection
  subnet_change_protection          = var.settings.subnet_change_protection
  tags = var.settings.tags
}
resource "aws_networkfirewall_firewall_policy" "this" {
  name = "${var.settings.name}-policy"
  firewall_policy {
    stateless_default_actions          = var.settings.stateless_default_actions
    stateless_fragment_default_actions = var.settings.stateless_fragment_default_actions
    dynamic "stateful_rule_group_reference" {
      for_each = aws_networkfirewall_rule_group.stateful
      content {
        resource_arn = stateful_rule_group_reference.value.arn
      }
    }
    dynamic "stateless_rule_group_reference" {
      for_each = aws_networkfirewall_rule_group.stateless
      content {
        resource_arn = stateless_rule_group_reference.value.arn
        priority     = 1
      }
    }
  }
  tags = var.settings.tags
}
resource "aws_networkfirewall_rule_group" "stateful" {
  for_each = { for rg in var.settings.stateful_rule_groups : rg.name => rg }
  capacity = each.value.capacity
  name     = each.value.name
  type     = "STATEFUL"
  rule_group {
    rules_source {
      rules_string = each.value.rules_string
    }
  }
  tags = var.settings.tags
}
resource "aws_networkfirewall_rule_group" "stateless" {
  for_each = { for rg in var.settings.stateless_rule_groups : rg.name => rg }
  capacity = each.value.capacity
  name     = each.value.name
  type     = "STATELESS"
  rule_group {
    rules_source {
      stateless_rules_and_custom_actions {
        dynamic "stateless_rule" {
          for_each = each.value.rules
          content {
            priority = stateless_rule.value.priority
            rule_definition {
              actions = stateless_rule.value.actions
              match_attributes {
                source {
                  address_definition = stateless_rule.value.source_cidr
                }
                destination {
                  address_definition = stateless_rule.value.destination_cidr
                }
              }
            }
          }
        }
      }
    }
  }
  tags = var.settings.tags
}
