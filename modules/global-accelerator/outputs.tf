output "accelerator_id" { value = aws_globalaccelerator_accelerator.this.id }
output "accelerator_dns_name" { value = aws_globalaccelerator_accelerator.this.dns_name }
output "accelerator_ip_sets" { value = aws_globalaccelerator_accelerator.this.ip_sets }
