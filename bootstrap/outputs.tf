output "state_bucket" {
  description = "Set as the TF_STATE_BUCKET repository variable."
  value       = aws_s3_bucket.state.bucket
}

output "ci_role_arns" {
  description = "Set as AWS_PLAN_ROLE_ARN (repository) and AWS_APPLY_ROLE_ARN (per environment)."
  value       = module.ci.role_arns
}
