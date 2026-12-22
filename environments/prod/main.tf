# Prod: three AZs, a NAT gateway in each, on-demand baseline plus tainted Spot for tolerant work.
module "platform" {
  source = "../../modules/platform"

  name                 = "platform-prod"
  vpc_cidr             = "10.20.0.0/16"
  azs                  = ["ca-central-1a", "ca-central-1b", "ca-central-1d"]
  nat_mode             = "per_az"
  kubernetes_version   = "1.36"
  public_access_cidrs  = var.public_access_cidrs
  admin_principal_arns = var.admin_principal_arns
  log_retention_days   = 90

  node_groups = {
    general = {
      instance_types = ["m7i.large"]
      min_size       = 3
      desired_size   = 3
      max_size       = 12
    }
    spot = {
      instance_types = ["m7i.large", "m6i.large", "m6a.large"]
      capacity_type  = "SPOT"
      min_size       = 0
      desired_size   = 0
      max_size       = 20
      labels         = { "workload-class" = "interruptible" }
      taints         = [{ key = "interruptible", value = "true", effect = "NO_SCHEDULE" }]
    }
  }
}
