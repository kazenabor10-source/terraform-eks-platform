variable "cluster_name" {
  description = "Cluster the association belongs to."
  type        = string
}

variable "namespace" {
  description = "Namespace of the service account."
  type        = string
}

variable "service_account" {
  description = "Service account that receives the role."
  type        = string
}

variable "role_name" {
  description = "Name of the IAM role to create."
  type        = string
}

variable "policy_json" {
  description = "Inline least-privilege policy for the workload."
  type        = string

  validation {
    condition = alltrue([
      for s in try(flatten([jsondecode(var.policy_json).Statement]), []) :
      try(s.Effect, "Allow") != "Allow" || !contains(try(flatten([s.Action]), []), "*")
    ])
    error_message = "policy_json must not allow Action \"*\". List the actions the workload needs."
  }
}
