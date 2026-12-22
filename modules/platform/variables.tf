variable "name" {
  description = "Platform name. Used for the VPC and the cluster."
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR. Must not overlap with other environments or on-premises ranges."
  type        = string
}

variable "azs" {
  description = "Availability zones, in a fixed order. Append only."
  type        = list(string)
}

variable "nat_mode" {
  description = "\"single\" or \"per_az\"."
  type        = string
}

variable "kubernetes_version" {
  description = "EKS minor version."
  type        = string
}

variable "public_access_cidrs" {
  description = "CIDRs allowed to reach the public API endpoint."
  type        = list(string)
  default     = []
}

variable "admin_principal_arns" {
  description = "IAM principals with cluster admin."
  type        = set(string)
}

variable "node_groups" {
  description = "Managed node groups. See modules/eks for the shape."
  type        = any
}

variable "log_retention_days" {
  description = "Retention for control plane and flow logs."
  type        = number
}

variable "deletion_protection" {
  description = "Block cluster deletion."
  type        = bool
  default     = true
}
