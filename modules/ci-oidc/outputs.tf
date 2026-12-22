output "role_arns" {
  description = "Role ARNs keyed by \"plan\" and \"apply-<environment>\"."
  value       = { for k, r in aws_iam_role.this : k => r.arn }
}
