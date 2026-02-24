# --- S3 Objects ---

resource "aws_s3_object" "this" {
  for_each = { for obj in var.settings.objects : obj.key => obj }

  bucket       = each.value.bucket
  key          = each.value.key
  source       = each.value.source
  content      = each.value.content
  content_type = each.value.content_type
  etag         = each.value.etag

  acl                    = each.value.acl
  cache_control          = each.value.cache_control
  content_disposition    = each.value.content_disposition
  content_encoding       = each.value.content_encoding
  server_side_encryption = each.value.server_side_encryption
  kms_key_id             = each.value.kms_key_id
  storage_class          = each.value.storage_class

  tags = merge(var.settings.tags, each.value.tags)
}
