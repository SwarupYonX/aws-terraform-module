# --- Cognito User Pool ---

resource "aws_cognito_user_pool" "this" {
  name = var.settings.user_pool_name

  # Sign-in configuration
  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  # Password policy
  password_policy {
    minimum_length                   = var.settings.password_minimum_length
    require_lowercase                = var.settings.password_require_lowercase
    require_uppercase                = var.settings.password_require_uppercase
    require_numbers                  = var.settings.password_require_numbers
    require_symbols                  = var.settings.password_require_symbols
    temporary_password_validity_days = 7
  }

  # Email verification
  verification_message_template {
    default_email_option = "CONFIRM_WITH_CODE"
    email_subject        = var.settings.verification_email_subject
    email_message        = var.settings.verification_email_message
  }

  # Schema attributes
  schema {
    attribute_data_type = "String"
    name                = "email"
    required            = true
    mutable             = true

    string_attribute_constraints {
      min_length = 1
      max_length = 256
    }
  }

  schema {
    attribute_data_type = "String"
    name                = "name"
    required            = true
    mutable             = true

    string_attribute_constraints {
      min_length = 1
      max_length = 256
    }
  }

  # Account recovery
  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  # MFA (optional SMS via SNS)
  mfa_configuration = var.settings.mfa_configuration

  tags = var.settings.tags
}

# --- Cognito User Pool Domain ---

resource "aws_cognito_user_pool_domain" "this" {
  domain       = var.settings.cognito_domain
  user_pool_id = aws_cognito_user_pool.this.id
}

# --- Cognito User Pool Client ---

resource "aws_cognito_user_pool_client" "this" {
  name         = var.settings.app_client_name
  user_pool_id = aws_cognito_user_pool.this.id

  generate_secret = false

  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["email", "openid", "profile"]

  callback_urls = var.settings.callback_urls
  logout_urls   = var.settings.logout_urls

  supported_identity_providers = concat(
    ["COGNITO"],
    var.settings.google_provider != null ? ["Google"] : [],
    var.settings.twitter_provider != null ? ["LoginWithAmazon"] : []
  )

  explicit_auth_flows = [
    "ALLOW_USER_SRP_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_PASSWORD_AUTH"
  ]

  # Token validity
  access_token_validity  = var.settings.access_token_validity
  id_token_validity      = var.settings.id_token_validity
  refresh_token_validity = var.settings.refresh_token_validity

  token_validity_units {
    access_token  = "hours"
    id_token      = "hours"
    refresh_token = "days"
  }
}

# --- Google Identity Provider ---

resource "aws_cognito_identity_provider" "google" {
  count = var.settings.google_provider != null ? 1 : 0

  user_pool_id  = aws_cognito_user_pool.this.id
  provider_name = "Google"
  provider_type = "Google"

  provider_details = {
    client_id        = var.settings.google_provider.client_id
    client_secret    = var.settings.google_provider.client_secret
    authorize_scopes = "email profile openid"
  }

  attribute_mapping = {
    email    = "email"
    name     = "name"
    username = "sub"
  }
}

# --- Twitter/X Identity Provider ---

resource "aws_cognito_identity_provider" "twitter" {
  count = var.settings.twitter_provider != null ? 1 : 0

  user_pool_id  = aws_cognito_user_pool.this.id
  provider_name = "Twitter"
  provider_type = "OIDC"

  provider_details = {
    client_id                     = var.settings.twitter_provider.client_id
    client_secret                 = var.settings.twitter_provider.client_secret
    authorize_scopes              = "users.read tweet.read"
    oidc_issuer                   = "https://api.twitter.com"
    attributes_request_method     = "GET"
    authorize_url                 = "https://twitter.com/i/oauth2/authorize"
    token_url                     = "https://api.twitter.com/2/oauth2/token"
    attributes_url                = "https://api.twitter.com/2/users/me"
    jwks_uri                      = "https://api.twitter.com/2/oauth2/jwks"
  }

  attribute_mapping = {
    email    = "email"
    name     = "name"
    username = "sub"
  }
}
