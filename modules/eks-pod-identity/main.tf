# --- EKS Pod Identity Associations ---

resource "aws_iam_role" "pod_identity" {
  for_each = { for assoc in var.settings.associations : assoc.name => assoc }

  name = each.value.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["sts:AssumeRole", "sts:TagSession"]
      Principal = {
        Service = "pods.eks.amazonaws.com"
      }
    }]
  })

  tags = merge(var.settings.tags, each.value.tags)
}

resource "aws_iam_role_policy_attachment" "pod_identity" {
  for_each = {
    for pair in flatten([
      for assoc in var.settings.associations : [
        for arn in assoc.policy_arns : {
          key        = "${assoc.name}-${md5(arn)}"
          role_name  = assoc.name
          policy_arn = arn
        }
      ]
    ]) : pair.key => pair
  }

  role       = aws_iam_role.pod_identity[each.value.role_name].name
  policy_arn = each.value.policy_arn
}

resource "aws_eks_pod_identity_association" "this" {
  for_each = { for assoc in var.settings.associations : assoc.name => assoc }

  cluster_name    = each.value.cluster_name
  namespace       = each.value.namespace
  service_account = each.value.service_account
  role_arn        = aws_iam_role.pod_identity[each.key].arn

  tags = merge(var.settings.tags, each.value.tags)
}
