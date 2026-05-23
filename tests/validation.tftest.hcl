mock_provider "aws" {}
mock_provider "aws" {
  alias = "dr"
}

run "rejects_uppercase_public_zone_name" {
  command = plan

  variables {
    project           = "test"
    environment       = "test"
    region            = "us-east-1"
    public_zone_name  = "Caps.example.com"
    private_zone_name = "test.internal"
    vpc_ids           = [{ id = "vpc-12345678" }]
  }

  expect_failures = [
    var.public_zone_name,
  ]
}

run "rejects_uppercase_private_zone_name" {
  command = plan

  variables {
    project           = "test"
    environment       = "test"
    region            = "us-east-1"
    public_zone_name  = "test.example.com"
    private_zone_name = "Caps.internal"
    vpc_ids           = [{ id = "vpc-12345678" }]
  }

  expect_failures = [
    var.private_zone_name,
  ]
}

run "rejects_empty_vpc_list" {
  command = plan

  variables {
    project           = "test"
    environment       = "test"
    region            = "us-east-1"
    public_zone_name  = "test.example.com"
    private_zone_name = "test.internal"
    vpc_ids           = []
  }

  expect_failures = [
    var.vpc_ids,
  ]
}

run "rejects_malformed_vpc_id" {
  command = plan

  variables {
    project           = "test"
    environment       = "test"
    region            = "us-east-1"
    public_zone_name  = "test.example.com"
    private_zone_name = "test.internal"
    vpc_ids           = [{ id = "not-a-vpc" }]
  }

  expect_failures = [
    var.vpc_ids,
  ]
}

run "rejects_malformed_vpc_region" {
  command = plan

  variables {
    project           = "test"
    environment       = "test"
    region            = "us-east-1"
    public_zone_name  = "test.example.com"
    private_zone_name = "test.internal"
    vpc_ids           = [{ id = "vpc-12345678", region = "nonsense" }]
  }

  expect_failures = [
    var.vpc_ids,
  ]
}

run "rejects_invalid_dr_zone_name" {
  command = plan

  variables {
    project           = "test"
    environment       = "test"
    region            = "us-east-1"
    public_zone_name  = "test.example.com"
    private_zone_name = "test.internal"
    vpc_ids           = [{ id = "vpc-12345678" }]
    dr_zone_name      = "NOT-A-VALID-FQDN"
  }

  expect_failures = [
    var.dr_zone_name,
  ]
}

run "rejects_project_too_short" {
  command = plan

  variables {
    project           = "ab"
    environment       = "test"
    region            = "us-east-1"
    public_zone_name  = "test.example.com"
    private_zone_name = "test.internal"
    vpc_ids           = [{ id = "vpc-12345678" }]
  }

  expect_failures = [
    var.project,
  ]
}

run "rejects_invalid_region" {
  command = plan

  variables {
    project           = "test"
    environment       = "test"
    region            = "not-a-region"
    public_zone_name  = "test.example.com"
    private_zone_name = "test.internal"
    vpc_ids           = [{ id = "vpc-12345678" }]
  }

  expect_failures = [
    var.region,
  ]
}
