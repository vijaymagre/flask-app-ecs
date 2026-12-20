# Offline plan test: uses mocked providers, so no AWS credentials are needed
# and nothing is created. Run with `terraform test` from environments/dev.

mock_provider "aws" {
  override_data {
    target = data.aws_availability_zones.available
    values = {
      names = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }
}

mock_provider "tls" {}

override_data {
  target = module.eks.data.tls_certificate.oidc[0]
  values = {
    certificates = [{ sha1_fingerprint = "9e99a48a9960b14926bb7f3b02e22da2b0ab7280" }]
  }
}

run "default_dev_plan" {
  command = plan

  assert {
    condition     = length(module.vpc.public_subnet_ids) == 2 && length(module.vpc.private_subnet_ids) == 2
    error_message = "Expected 2 public and 2 private subnets."
  }

  assert {
    condition     = length(module.vpc.nat_gateway_ids) == 1
    error_message = "Expected a single NAT gateway by default."
  }

  assert {
    condition     = module.eks.cloudwatch_log_group_name == "/aws/eks/flask-app-dev/cluster"
    error_message = "Control plane log group name is wrong."
  }

  assert {
    condition     = length(module.node_groups) == 1 && contains(keys(module.node_groups), "general")
    error_message = "Expected one managed node group named general."
  }
}

run "ha_three_az_plan" {
  command = plan

  variables {
    az_count           = 3
    single_nat_gateway = false
    node_groups = {
      general = {}
      spot    = { capacity_type = "SPOT", instance_types = ["t3.large", "t3a.large"] }
    }
  }

  assert {
    condition     = length(module.vpc.private_subnet_ids) == 3 && length(module.vpc.nat_gateway_ids) == 3
    error_message = "Expected 3 private subnets and one NAT gateway per AZ."
  }

  assert {
    condition     = length(module.node_groups) == 2
    error_message = "Expected two managed node groups."
  }
}

run "rejects_single_az" {
  command = plan

  variables {
    az_count = 1
  }

  expect_failures = [var.az_count]
}
