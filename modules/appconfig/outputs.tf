output "application_id" { value = aws_appconfig_application.this.id }
output "environment_ids" { value = { for name, env in aws_appconfig_environment.this : name => env.environment_id } }
output "profile_ids" { value = { for name, cp in aws_appconfig_configuration_profile.this : name => cp.configuration_profile_id } }
