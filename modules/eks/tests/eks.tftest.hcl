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

variables {
  cluster_name             = "test"
  kubernetes_version       = "1.36"
  node_subnet_ids          = ["subnet-a", "subnet-b"]
  control_plane_subnet_ids = ["subnet-c", "subnet-d"]
  admin_principal_arns     = ["arn:aws:iam::111122223333:role/platform-admin"]
  node_groups = {
    general = {
      instance_types = ["m7i.large"]
      min_size       = 2
      desired_size   = 3
      max_size       = 6
    }
  }
}

run "secure_by_default" {
  command = plan

  assert {
    condition     = aws_eks_cluster.this.vpc_config[0].endpoint_public_access == false
    error_message = "The API endpoint must be private unless CIDRs are given."
  }
  assert {
    condition     = aws_eks_cluster.this.access_config[0].bootstrap_cluster_creator_admin_permissions == false
    error_message = "The CI role that creates the cluster must not become a hidden admin."
  }
  assert {
    condition     = aws_eks_cluster.this.deletion_protection
    error_message = "Deletion protection must default to on."
  }
  assert {
    condition     = contains(aws_eks_cluster.this.enabled_cluster_log_types, "audit")
    error_message = "Audit logs are required for incident investigation."
  }
}

run "nodes_do_not_leak_credentials_to_pods" {
  command = plan

  assert {
    condition = alltrue([
      for lt in aws_launch_template.node :
      lt.metadata_options[0].http_tokens == "required" && lt.metadata_options[0].http_put_response_hop_limit == 1
    ])
    error_message = "IMDSv2 with hop limit 1 is required."
  }
  assert {
    condition     = !contains([for a in aws_iam_role_policy_attachment.node : a.policy_arn], "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy")
    error_message = "The CNI policy belongs to the CNI pod role, not the node role."
  }
}

run "public_endpoint_is_limited_to_given_cidrs" {
  command = plan

  variables {
    public_access_cidrs = ["203.0.113.10/32"]
  }

  assert {
    condition     = aws_eks_cluster.this.vpc_config[0].endpoint_public_access && aws_eks_cluster.this.vpc_config[0].public_access_cidrs == toset(["203.0.113.10/32"])
    error_message = "The public endpoint must accept only the given CIDRs."
  }
}

run "rejects_an_open_api" {
  command = plan
  variables {
    public_access_cidrs = ["0.0.0.0/0"]
  }
  expect_failures = [var.public_access_cidrs]
}

run "rejects_a_cluster_nobody_can_enter" {
  command = plan
  variables {
    admin_principal_arns = []
  }
  expect_failures = [var.admin_principal_arns]
}

run "rejects_only_tainted_node_groups" {
  command = plan
  variables {
    node_groups = {
      gpu = {
        instance_types = ["g6.xlarge"]
        min_size       = 1
        desired_size   = 1
        max_size       = 1
        taints         = [{ key = "gpu", effect = "NO_SCHEDULE" }]
      }
    }
  }
  expect_failures = [var.node_groups]
}
