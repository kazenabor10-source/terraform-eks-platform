mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  name              = "test"
  repository        = "acme/platform"
  environments      = ["dev", "prod"]
  state_bucket_arn  = "arn:aws:s3:::state"
  apply_policy_arns = ["arn:aws:iam::aws:policy/PowerUserAccess"]
}

run "one_apply_role_per_environment" {
  command = plan

  assert {
    condition     = toset(keys(aws_iam_role.this)) == toset(["plan", "apply-dev", "apply-prod"])
    error_message = "Expected one plan role and one apply role per environment."
  }
}

run "pull_requests_cannot_reach_apply_roles" {
  command = plan

  assert {
    condition     = local.trust["apply-prod"] == ["repo:acme/platform:environment:prod"]
    error_message = "The prod role must trust only the approved prod environment."
  }
  assert {
    condition     = alltrue([for subjects in values(local.trust) : alltrue([for s in subjects : !strcontains(s, "*")])])
    error_message = "OIDC subjects must not contain wildcards."
  }
}

run "rejects_wildcard_repository" {
  command = plan
  variables {
    repository = "acme/*"
  }
  expect_failures = [var.repository]
}
