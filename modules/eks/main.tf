# --- EKS Cluster ---

resource "aws_eks_cluster" "this" {
  name     = var.settings.cluster_name
  role_arn = var.settings.cluster_role_arn
  version  = var.settings.cluster_version

  vpc_config {
    subnet_ids              = var.settings.subnet_ids
    security_group_ids      = var.settings.security_group_ids
    endpoint_private_access = var.settings.endpoint_private_access
    endpoint_public_access  = var.settings.endpoint_public_access
    public_access_cidrs     = var.settings.public_access_cidrs
  }

  dynamic "encryption_config" {
    for_each = var.settings.kms_key_arn != null ? [1] : []
    content {
      provider {
        key_arn = var.settings.kms_key_arn
      }
      resources = ["secrets"]
    }
  }

  enabled_cluster_log_types = var.settings.enabled_cluster_log_types

  tags = var.settings.tags

  depends_on = [aws_cloudwatch_log_group.this]
}

# --- CloudWatch Log Group for Cluster ---

resource "aws_cloudwatch_log_group" "this" {
  count = length(var.settings.enabled_cluster_log_types) > 0 ? 1 : 0

  name              = "/aws/eks/${var.settings.cluster_name}/cluster"
  retention_in_days = var.settings.cluster_log_retention_days

  tags = var.settings.tags
}

# --- EKS Addons ---

resource "aws_eks_addon" "this" {
  for_each = { for addon in var.settings.addons : addon.name => addon }

  cluster_name             = aws_eks_cluster.this.name
  addon_name               = each.value.name
  addon_version            = each.value.version
  resolve_conflicts_on_create = each.value.resolve_conflicts
  resolve_conflicts_on_update = each.value.resolve_conflicts
  service_account_role_arn = each.value.service_account_role_arn

  tags = var.settings.tags
}

# --- OIDC Provider for IRSA ---

data "tls_certificate" "this" {
  count = var.settings.enable_irsa ? 1 : 0
  url   = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "this" {
  count = var.settings.enable_irsa ? 1 : 0

  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.this[0].certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.this.identity[0].oidc[0].issuer

  tags = var.settings.tags
}

# --- EKS Managed Node Groups ---

resource "aws_eks_node_group" "this" {
  for_each = { for ng in var.settings.managed_node_groups : ng.name => ng }

  cluster_name    = aws_eks_cluster.this.name
  node_group_name = each.value.name
  node_role_arn   = each.value.node_role_arn
  subnet_ids      = each.value.subnet_ids != null ? each.value.subnet_ids : var.settings.subnet_ids
  instance_types  = each.value.instance_types
  capacity_type   = each.value.capacity_type
  disk_size       = each.value.disk_size
  ami_type        = each.value.ami_type

  scaling_config {
    desired_size = each.value.desired_size
    max_size     = each.value.max_size
    min_size     = each.value.min_size
  }

  dynamic "update_config" {
    for_each = each.value.max_unavailable != null ? [1] : []
    content {
      max_unavailable = each.value.max_unavailable
    }
  }

  labels = each.value.labels

  dynamic "taint" {
    for_each = each.value.taints
    content {
      key    = taint.value.key
      value  = taint.value.value
      effect = taint.value.effect
    }
  }

  tags = merge(var.settings.tags, each.value.tags)
}

# --- Fargate Profiles ---

resource "aws_eks_fargate_profile" "this" {
  for_each = { for fp in var.settings.fargate_profiles : fp.name => fp }

  cluster_name           = aws_eks_cluster.this.name
  fargate_profile_name   = each.value.name
  pod_execution_role_arn = each.value.pod_execution_role_arn
  subnet_ids             = each.value.subnet_ids != null ? each.value.subnet_ids : var.settings.subnet_ids

  dynamic "selector" {
    for_each = each.value.selectors
    content {
      namespace = selector.value.namespace
      labels    = selector.value.labels
    }
  }

  tags = merge(var.settings.tags, each.value.tags)
}

# --- EKS Access Entries ---

resource "aws_eks_access_entry" "this" {
  for_each = { for entry in var.settings.access_entries : entry.principal_arn => entry }

  cluster_name  = aws_eks_cluster.this.name
  principal_arn = each.value.principal_arn
  type          = each.value.type

  tags = var.settings.tags
}

resource "aws_eks_access_policy_association" "this" {
  for_each = {
    for pair in flatten([
      for entry in var.settings.access_entries : [
        for pol in entry.policy_associations : {
          key           = "${entry.principal_arn}-${pol.policy_arn}"
          principal_arn = entry.principal_arn
          policy_arn    = pol.policy_arn
          access_scope  = pol.access_scope
        }
      ]
    ]) : pair.key => pair
  }

  cluster_name  = aws_eks_cluster.this.name
  principal_arn = each.value.principal_arn
  policy_arn    = each.value.policy_arn

  access_scope {
    type       = each.value.access_scope.type
    namespaces = each.value.access_scope.namespaces
  }
}
