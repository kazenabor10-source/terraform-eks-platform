variable "name" {
  description = "Prefix for role names."
  type        = string
}

variable "repository" {
  description = "GitHub repository as owner/name."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.repository))
    error_message = "repository must be owner/name with no wildcards."
  }
}

variable "environments" {
  description = "GitHub environments that may apply. Each gets its own role."
  type        = set(string)
}

variable "state_bucket_arn" {
  description = "Bucket that holds remote state."
  type        = string
}

variable "apply_policy_arns" {
  description = "Managed policies for the apply roles. Narrow these as the platform settles."
  type        = set(string)
}
