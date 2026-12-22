locals {
  # DaemonSets that nodes need in order to become Ready.
  addons_before_nodes = {
    "eks-pod-identity-agent" = null
    "kube-proxy"             = null
    "vpc-cni"                = { service_account = "aws-node", role_arn = aws_iam_role.vpc_cni.arn }
  }

  # Deployments that stay Pending until nodes exist.
  addons_after_nodes = {
    "coredns"            = null
    "aws-ebs-csi-driver" = { service_account = "ebs-csi-controller-sa", role_arn = aws_iam_role.ebs_csi.arn }
  }
}

# Default version for this Kubernetes minor, so a cluster upgrade moves the add-ons with it.
data "aws_eks_addon_version" "this" {
  for_each = toset(concat(keys(local.addons_before_nodes), keys(local.addons_after_nodes)))

  addon_name         = each.value
  kubernetes_version = aws_eks_cluster.this.version
}

resource "aws_eks_addon" "before_nodes" {
  for_each = local.addons_before_nodes

  cluster_name  = aws_eks_cluster.this.name
  addon_name    = each.key
  addon_version = data.aws_eks_addon_version.this[each.key].version

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "PRESERVE"

  dynamic "pod_identity_association" {
    for_each = each.value == null ? [] : [each.value]
    content {
      service_account = pod_identity_association.value.service_account
      role_arn        = pod_identity_association.value.role_arn
    }
  }
}

resource "aws_eks_addon" "after_nodes" {
  for_each = local.addons_after_nodes

  cluster_name  = aws_eks_cluster.this.name
  addon_name    = each.key
  addon_version = data.aws_eks_addon_version.this[each.key].version

  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "PRESERVE"

  dynamic "pod_identity_association" {
    for_each = each.value == null ? [] : [each.value]
    content {
      service_account = pod_identity_association.value.service_account
      role_arn        = pod_identity_association.value.role_arn
    }
  }

  depends_on = [aws_eks_node_group.this]
}
