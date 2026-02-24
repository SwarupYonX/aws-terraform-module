# --- ECR Repositories ---

resource "aws_ecr_repository" "this" {
  for_each = { for repo in var.settings.repositories : repo.name => repo }

  name                 = each.value.name
  image_tag_mutability = each.value.image_tag_mutability
  force_delete         = each.value.force_delete

  image_scanning_configuration {
    scan_on_push = each.value.scan_on_push
  }

  dynamic "encryption_configuration" {
    for_each = each.value.kms_key_id != null ? [1] : []
    content {
      encryption_type = "KMS"
      kms_key         = each.value.kms_key_id
    }
  }

  tags = merge(var.settings.tags, each.value.tags)
}

# --- ECR Lifecycle Policies ---

resource "aws_ecr_lifecycle_policy" "this" {
  for_each = {
    for repo in var.settings.repositories : repo.name => repo
    if repo.lifecycle_policy != null
  }

  repository = aws_ecr_repository.this[each.key].name
  policy     = each.value.lifecycle_policy
}

# --- ECR Repository Policies ---

resource "aws_ecr_repository_policy" "this" {
  for_each = {
    for repo in var.settings.repositories : repo.name => repo
    if repo.repository_policy != null
  }

  repository = aws_ecr_repository.this[each.key].name
  policy     = each.value.repository_policy
}
