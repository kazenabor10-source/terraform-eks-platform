mock_provider "aws" {
  mock_resource "aws_launch_template" {
    defaults = {
      id = "lt-0123456789abcdef0"
    }
  }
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

run "network_and_cluster_fit_together" {
  command = plan

  variables {
    name                 = "test"
    vpc_cidr             = "10.30.0.0/16"
    azs                  = ["ca-central-1a", "ca-central-1b", "ca-central-1d"]
    nat_mode             = "per_az"
    kubernetes_version   = "1.36"
    admin_principal_arns = ["arn:aws:iam::111122223333:role/platform-admin"]
    log_retention_days   = 30
    node_groups = {
      general = { instance_types = ["m7i.large"], min_size = 2, desired_size = 2, max_size = 4 }
    }
  }

  assert {
    condition     = output.cluster_name == "test"
    error_message = "The cluster should take the platform name."
  }
}
