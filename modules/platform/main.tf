module "network" {
  source = "../network"

  name                    = var.name
  cluster_name            = var.name
  cidr_block              = var.vpc_cidr
  azs                     = var.azs
  nat_mode                = var.nat_mode
  flow_log_retention_days = var.log_retention_days
}

module "eks" {
  source = "../eks"

  cluster_name             = var.name
  kubernetes_version       = var.kubernetes_version
  node_subnet_ids          = module.network.private_subnet_ids
  control_plane_subnet_ids = module.network.intra_subnet_ids
  public_access_cidrs      = var.public_access_cidrs
  admin_principal_arns     = var.admin_principal_arns
  node_groups              = var.node_groups
  log_retention_days       = var.log_retention_days
  deletion_protection      = var.deletion_protection
}
