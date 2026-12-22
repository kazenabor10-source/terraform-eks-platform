variable "region" {
  description = "AWS region."
  type        = string
  default     = "ca-central-1"
}

variable "name" {
  description = "Prefix for the state bucket and CI roles."
  type        = string
}

variable "repository" {
  description = "GitHub repository as owner/name."
  type        = string
}

variable "apply_policy_arns" {
  description = "Managed policies for the apply roles. The platform creates IAM roles, so PowerUserAccess alone is not enough."
  type        = set(string)
  default = [
    "arn:aws:iam::aws:policy/PowerUserAccess",
    "arn:aws:iam::aws:policy/IAMFullAccess",
  ]
}
