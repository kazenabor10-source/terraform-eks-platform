mock_provider "aws" {
  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::111122223333:role/mock"
    }
  }
  mock_resource "aws_kms_key" {
    defaults = {
      arn = "arn:aws:kms:ca-central-1:111122223333:key/00000000-0000-0000-0000-000000000000"
    }
  }
  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:ca-central-1:111122223333:log-group:mock"
    }
  }
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  cluster_name    = "test"
  namespace       = "orders"
  service_account = "orders-api"
  role_name       = "test-orders-api"
}

run "accepts_a_scoped_policy" {
  command = plan

  variables {
    policy_json = "{\"Statement\":[{\"Effect\":\"Allow\",\"Action\":[\"s3:GetObject\"],\"Resource\":\"arn:aws:s3:::b/*\"}]}"
  }

  assert {
    condition     = aws_eks_pod_identity_association.this.service_account == "orders-api"
    error_message = "The role must be bound to the requested service account."
  }
}

run "rejects_wildcard_actions" {
  command = plan

  variables {
    policy_json = "{\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"*\",\"Resource\":\"*\"}]}"
  }

  expect_failures = [var.policy_json]
}

run "rejects_a_wildcard_hidden_in_a_list" {
  command = plan

  variables {
    policy_json = "{\"Statement\":{\"Effect\":\"Allow\",\"Action\":[\"s3:GetObject\",\"*\"],\"Resource\":\"*\"}}"
  }

  expect_failures = [var.policy_json]
}
