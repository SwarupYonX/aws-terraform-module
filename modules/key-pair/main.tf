# --- EC2 Key Pair ---

resource "aws_key_pair" "this" {
  for_each = { for kp in var.settings.key_pairs : kp.name => kp }

  key_name   = each.value.name
  public_key = each.value.public_key

  tags = merge(var.settings.tags, each.value.tags)
}
