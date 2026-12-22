# Dev trades availability for cost: two AZs, one NAT gateway, Spot nodes, short retention.
module "platform" {
  source = "../../modules/platform"

  name                 = "platform-dev"
  vpc_cidr             = "10.10.0.0/16"
  azs                  = ["ca-central-1a", "ca-central-1b"]
  nat_mode             = "single"
  kubernetes_version   = "1.36"
  public_access_cidrs  = var.public_access_cidrs
  admin_principal_arns = var.admin_principal_arns
  log_retention_days   = 14
  deletion_protection  = false

  node_groups = {
    general = {
      # Several similar types give Spot more pools to draw from.
      instance_types = ["m7i.large", "m6i.large", "m6a.large"]
      capacity_type  = "SPOT"
      min_size       = 2
      desired_size   = 2
      max_size       = 5
    }
  }
}
