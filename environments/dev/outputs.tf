output "cluster_name" {
  description = "Use with: aws eks update-kubeconfig --name <value>"
  value       = module.platform.cluster_name
}
