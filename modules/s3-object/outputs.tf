output "object_ids" {
  description = "Map of object keys to their IDs"
  value       = { for key, obj in aws_s3_object.this : key => obj.id }
}

output "object_etags" {
  description = "Map of object keys to their ETags"
  value       = { for key, obj in aws_s3_object.this : key => obj.etag }
}

output "object_version_ids" {
  description = "Map of object keys to their version IDs"
  value       = { for key, obj in aws_s3_object.this : key => obj.version_id }
}
