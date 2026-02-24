variable "settings" {
  description = "Cognito User Pool configuration."
  type = object({
    user_pool_name = string
    app_client_name = optional(string, "focusfive-web-client")
    cognito_domain  = string

    # Password policy
    password_minimum_length    = optional(number, 6)
    password_require_lowercase = optional(bool, false)
    password_require_uppercase = optional(bool, false)
    password_require_numbers   = optional(bool, false)
    password_require_symbols   = optional(bool, false)

    # Email verification
    verification_email_subject = optional(string, "Focus Five — Verify Your Email")
    verification_email_message = optional(string, "Your verification code is {####}")

    # MFA
    mfa_configuration = optional(string, "OFF")

    # OAuth callback/logout URLs
    callback_urls = list(string)
    logout_urls   = list(string)

    # Token validity
    access_token_validity  = optional(number, 1)
    id_token_validity      = optional(number, 1)
    refresh_token_validity = optional(number, 30)

    # Social providers (set to null to skip)
    google_provider = optional(object({
      client_id     = string
      client_secret = string
    }))

    twitter_provider = optional(object({
      client_id     = string
      client_secret = string
    }))

    tags = optional(map(string), {})
  })
}
