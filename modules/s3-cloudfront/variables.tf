variable "settings" {
  description = "S3 + CloudFront configuration."
  type = object({
    # S3 — Frontend
    frontend_bucket_name = string
    force_destroy        = optional(bool, true)
    enable_versioning    = optional(bool, false)

    # S3 — Assets (optional)
    create_assets_bucket = optional(bool, true)
    assets_bucket_name   = optional(string, null)
    cors_allowed_origins = optional(list(string), ["*"])

    # CloudFront
    cloudfront_comment  = optional(string, "Focus Five CDN")
    domain_names        = optional(list(string), [])
    acm_certificate_arn = optional(string, null)
    price_class         = optional(string, "PriceClass_100")

    tags = optional(map(string), {})
  })
}
