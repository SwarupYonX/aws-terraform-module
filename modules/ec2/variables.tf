variable "settings" {
  description = "EC2 Instance configuration."
  type = object({
    instances = list(object({
      name                        = string
      ami                         = string
      instance_type               = string
      key_name                    = optional(string, null)
      subnet_id                   = string
      vpc_security_group_ids      = optional(list(string), [])
      iam_instance_profile        = optional(string, null)
      user_data                   = optional(string, null)
      user_data_base64            = optional(string, null)
      associate_public_ip_address = optional(bool, false)
      monitoring                  = optional(bool, true)
      disable_api_termination     = optional(bool, false)
      create_eip                  = optional(bool, false)

      root_block_device = optional(object({
        volume_type           = optional(string, "gp3")
        volume_size           = optional(number, 20)
        iops                  = optional(number, null)
        throughput            = optional(number, null)
        encrypted             = optional(bool, true)
        kms_key_id            = optional(string, null)
        delete_on_termination = optional(bool, true)
      }))

      ebs_block_devices = optional(list(object({
        device_name           = string
        volume_type           = optional(string, "gp3")
        volume_size           = number
        iops                  = optional(number, null)
        encrypted             = optional(bool, true)
        kms_key_id            = optional(string, null)
        delete_on_termination = optional(bool, true)
      })), [])

      tags = optional(map(string), {})
    }))
    tags = optional(map(string), {})
  })
}
