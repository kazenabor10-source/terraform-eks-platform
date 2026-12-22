variable "name" {
  description = "Prefix for every network resource."
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster that will discover these subnets through tags."
  type        = string
}

variable "cidr_block" {
  description = "VPC CIDR. Must be between /16 and /20 so the subnet layout fits."
  type        = string

  validation {
    condition = (
      can(cidrhost(var.cidr_block, 0)) &&
      try(tonumber(split("/", var.cidr_block)[1]) >= 16 && tonumber(split("/", var.cidr_block)[1]) <= 20, false)
    )
    error_message = "cidr_block must be a valid IPv4 CIDR with a prefix from /16 to /20."
  }
}

variable "azs" {
  description = "Availability zones, in a fixed order. Append only: each zone's position decides its CIDRs."
  type        = list(string)

  validation {
    condition     = length(var.azs) >= 2 && length(var.azs) <= 4 && length(distinct(var.azs)) == length(var.azs)
    error_message = "Give 2 to 4 distinct AZs. EKS needs two; the subnet layout supports four."
  }
}

variable "nat_mode" {
  description = "\"single\" is cheaper but one AZ outage cuts all egress. \"per_az\" isolates the failure."
  type        = string

  validation {
    condition     = contains(["single", "per_az"], var.nat_mode)
    error_message = "nat_mode must be \"single\" or \"per_az\"."
  }
}

variable "flow_log_retention_days" {
  description = "Days to keep VPC flow logs."
  type        = number
  default     = 30
}
