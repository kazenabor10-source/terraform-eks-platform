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
  mock_data "aws_region" {
    defaults = {
      region = "ca-central-1"
    }
  }
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  name         = "test"
  cluster_name = "test"
  cidr_block   = "10.20.0.0/16"
  azs          = ["ca-central-1a", "ca-central-1b", "ca-central-1d"]
  nat_mode     = "single"
}

run "subnet_layout_for_a_slash_16" {
  command = plan

  assert {
    condition     = [for s in aws_subnet.private : s.cidr_block] == ["10.20.0.0/19", "10.20.32.0/19", "10.20.64.0/19"]
    error_message = "Private subnets moved. That would replace every node."
  }
  assert {
    condition     = [for s in aws_subnet.public : s.cidr_block] == ["10.20.192.0/22", "10.20.196.0/22", "10.20.200.0/22"]
    error_message = "Public subnets moved."
  }
  assert {
    condition     = [for s in aws_subnet.intra : s.cidr_block] == ["10.20.240.0/24", "10.20.241.0/24", "10.20.242.0/24"]
    error_message = "Intra subnets moved."
  }
}

run "single_nat_still_routes_every_az" {
  command = plan

  assert {
    condition     = length(aws_nat_gateway.this) == 1
    error_message = "Single mode must create exactly one NAT gateway."
  }
  assert {
    condition     = length(aws_route.private_nat) == 3
    error_message = "Every private route table still needs a default route."
  }
}

run "per_az_nat_isolates_zones" {
  command = plan

  variables {
    nat_mode = "per_az"
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 3
    error_message = "per_az mode must create one NAT gateway per AZ."
  }
}

run "load_balancer_discovery_tags" {
  command = plan

  assert {
    condition     = alltrue([for s in aws_subnet.public : s.tags["kubernetes.io/role/elb"] == "1"])
    error_message = "Without this tag, internet-facing load balancers cannot find subnets."
  }
  assert {
    condition     = alltrue([for s in aws_subnet.private : s.tags["kubernetes.io/role/internal-elb"] == "1"])
    error_message = "Without this tag, internal load balancers cannot find subnets."
  }
}

run "rejects_a_cidr_that_is_too_small" {
  command = plan

  variables {
    cidr_block = "10.20.0.0/24"
  }

  expect_failures = [var.cidr_block]
}

run "rejects_a_duplicate_az" {
  command = plan

  variables {
    azs = ["ca-central-1a", "ca-central-1a"]
  }

  expect_failures = [var.azs]
}
