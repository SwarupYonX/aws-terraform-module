output "cluster_id" {
  description = "The ID of the EKS cluster"
  value       = aws_eks_cluster.this.id
}

output "cluster_arn" {
  description = "The ARN of the EKS cluster"
  value       = aws_eks_cluster.this.arn
}

output "cluster_endpoint" {
  description = "The endpoint for the EKS cluster"
  value       = aws_eks_cluster.this.endpoint
}

output "cluster_certificate_authority" {
  description = "The base64-encoded certificate authority data"
  value       = aws_eks_cluster.this.certificate_authority[0].data
}

output "cluster_oidc_issuer_url" {
  description = "The URL of the OIDC identity provider"
  value       = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

output "oidc_provider_arn" {
  description = "The ARN of the OIDC provider (for IRSA)"
  value       = try(aws_iam_openid_connect_provider.this[0].arn, null)
}

output "node_group_arns" {
  description = "Map of node group names to ARNs"
  value       = { for name, ng in aws_eks_node_group.this : name => ng.arn }
}

output "fargate_profile_arns" {
  description = "Map of Fargate profile names to ARNs"
  value       = { for name, fp in aws_eks_fargate_profile.this : name => fp.arn }
}
