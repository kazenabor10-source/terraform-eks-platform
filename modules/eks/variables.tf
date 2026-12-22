variable "cluster_name" {
  description = "Cluster name."
  type        = string
}

variable "kubernetes_version" {
  description = "Control plane minor version, e.g. \"1.36\". Upgrade one minor at a time."
  type        = string

  validation {
    condition     = can(regex("^1\\.[0-9]{2}$", var.kubernetes_version))
    error_message = "Use a minor version such as \"1.36\", without a patch number."
  }
}

variable "node_subnet_ids" {
  description = "Private subnets for worker nodes."
  type        = list(string)
}

variable "control_plane_subnet_ids" {
  description = "Subnets for the control plane interfaces. At least two AZs."
  type        = list(string)
}

variable "public_access_cidrs" {
  description = "CIDRs allowed to reach the public API endpoint. Empty keeps the endpoint private."
  type        = list(string)
  default     = []

  validation {
    condition     = !contains(var.public_access_cidrs, "0.0.0.0/0")
    error_message = "Do not open the Kubernetes API to the whole internet."
  }
}

variable "admin_principal_arns" {
  description = "IAM principals that get cluster admin. Keep this to a break-glass role and platform engineers."
  type        = set(string)

  validation {
    condition     = length(var.admin_principal_arns) > 0
    error_message = "Set at least one admin. The cluster creator gets no implicit access, so an empty list locks everyone out."
  }
}

variable "node_groups" {
  description = "Managed node groups, keyed by name."
  type = map(object({
    instance_types = list(string)
    capacity_type  = optional(string, "ON_DEMAND")
    min_size       = number
    max_size       = number
    desired_size   = number
    disk_size_gb   = optional(number, 50)
    labels         = optional(map(string), {})
    taints = optional(list(object({
      key    = string
      value  = optional(string)
      effect = string
    })), [])
  }))

  validation {
    condition = alltrue([
      for g in values(var.node_groups) : g.min_size <= g.desired_size && g.desired_size <= g.max_size
    ])
    error_message = "Each node group needs min_size <= desired_size <= max_size."
  }

  validation {
    condition     = anytrue([for g in values(var.node_groups) : length(g.taints) == 0])
    error_message = "At least one node group must be untainted, or CoreDNS cannot be scheduled."
  }
}

variable "log_retention_days" {
  description = "Days to keep control plane logs."
  type        = number
  default     = 90
}

variable "deletion_protection" {
  description = "Block cluster deletion through the API."
  type        = bool
  default     = true
}
