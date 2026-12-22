variable "region" {
  description = "AWS region."
  type        = string
  default     = "ca-central-1"
}

variable "admin_principal_arns" {
  description = "IAM principals with cluster admin."
  type        = set(string)
}

variable "public_access_cidrs" {
  description = "CIDRs allowed to reach the public API endpoint."
  type        = list(string)
  default     = []
}

variable "cost_centre" {
  description = "Cost allocation tag."
  type        = string
  default     = "platform"
}
