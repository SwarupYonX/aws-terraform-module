output "lustre_ids" {
  description = "Map of Lustre file system names to IDs"
  value       = { for name, fs in aws_fsx_lustre_file_system.this : name => fs.id }
}

output "ontap_ids" {
  description = "Map of ONTAP file system names to IDs"
  value       = { for name, fs in aws_fsx_ontap_file_system.this : name => fs.id }
}

output "openzfs_ids" {
  description = "Map of OpenZFS file system names to IDs"
  value       = { for name, fs in aws_fsx_openzfs_file_system.this : name => fs.id }
}

output "windows_ids" {
  description = "Map of Windows file system names to IDs"
  value       = { for name, fs in aws_fsx_windows_file_system.this : name => fs.id }
}
