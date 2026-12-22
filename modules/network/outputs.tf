output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.this.id
}

output "private_subnet_ids" {
  description = "Subnets for nodes and pods, ordered by AZ."
  value       = [for az in var.azs : aws_subnet.private[az].id]
}

output "public_subnet_ids" {
  description = "Subnets for internet-facing load balancers, ordered by AZ."
  value       = [for az in var.azs : aws_subnet.public[az].id]
}

output "intra_subnet_ids" {
  description = "Subnets with no internet route, for control plane interfaces."
  value       = [for az in var.azs : aws_subnet.intra[az].id]
}
