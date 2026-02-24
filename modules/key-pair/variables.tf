variable "settings" {
  description = "EC2 Key Pair configuration."
  type = object({
    key_pairs = list(object({
      name       = string
      public_key = string
      tags       = optional(map(string), {})
    }))
    tags = optional(map(string), {})
  })
}
