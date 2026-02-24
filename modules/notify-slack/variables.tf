variable "settings" {
  description = "Slack notification Lambda configuration."
  type = object({
    name              = string
    slack_webhook_url = string
    slack_channel     = string
    slack_username    = optional(string, "aws-notify")
    slack_emoji       = optional(string, ":aws:")
    lambda_zip_path   = string
    create_sns_topic  = optional(bool, true)
    sns_topic_arn     = optional(string, null)
    tags              = optional(map(string), {})
  })
}
