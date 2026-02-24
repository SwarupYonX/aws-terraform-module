output "cluster_id" { value = aws_redshift_cluster.this.id }
output "cluster_arn" { value = aws_redshift_cluster.this.arn }
output "cluster_endpoint" { value = aws_redshift_cluster.this.endpoint }
output "cluster_dns_name" { value = aws_redshift_cluster.this.dns_name }
