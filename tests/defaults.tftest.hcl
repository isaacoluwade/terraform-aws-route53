mock_provider "aws" {}
mock_provider "aws" {
  alias = "dr"
}

variables {
  project           = "test"
  environment       = "test"
  region            = "us-east-1"
  public_zone_name  = "test.example.com"
  private_zone_name = "test.internal"
  vpc_ids = [
    { id = "vpc-12345678" },
  ]
}

run "public_zone_created_with_input_name" {
  command = plan

  assert {
    condition     = aws_route53_zone.public.name == "test.example.com"
    error_message = "public zone name should match the input"
  }
}

run "private_zone_created_with_input_name" {
  command = plan

  assert {
    condition     = aws_route53_zone.private.name == "test.internal"
    error_message = "private zone name should match the input"
  }
}

run "private_zone_attached_to_provided_vpc" {
  command = plan

  assert {
    condition     = aws_route53_zone.private.vpc[0].vpc_id == "vpc-12345678"
    error_message = "private zone must attach to the provided VPC"
  }
}

run "private_zone_vpc_region_defaults_to_var_region" {
  command = plan

  assert {
    condition     = aws_route53_zone.private.vpc[0].vpc_region == "us-east-1"
    error_message = "when vpc_ids[*].region is omitted, vpc_region must default to var.region"
  }
}

run "no_dr_zone_without_dr_zone_name" {
  command = plan

  assert {
    condition     = length(aws_route53_zone.dr) == 0
    error_message = "no DR zone should exist when dr_zone_name is null"
  }
}

run "dr_zone_id_output_is_null_when_disabled" {
  command = plan

  assert {
    condition     = output.dr_zone_id == null
    error_message = "dr_zone_id output should be null when DR is not configured"
  }
}

run "public_zone_has_type_tag" {
  command = plan

  assert {
    condition     = aws_route53_zone.public.tags["Type"] == "public"
    error_message = "public zone must carry Type=public tag"
  }
}

run "private_zone_has_type_tag" {
  command = plan

  assert {
    condition     = aws_route53_zone.private.tags["Type"] == "private"
    error_message = "private zone must carry Type=private tag"
  }
}

run "dr_zone_created_when_dr_zone_name_set" {
  command = plan

  variables {
    dr_zone_name = "dr.test.example.com"
  }

  assert {
    condition     = length(aws_route53_zone.dr) == 1
    error_message = "DR zone should be created when dr_zone_name is set"
  }

  assert {
    condition     = aws_route53_zone.dr[0].tags["Type"] == "public-dr"
    error_message = "DR zone must carry Type=public-dr tag"
  }
}

run "multi_region_vpc_attachment" {
  command = plan

  variables {
    vpc_ids = [
      { id = "vpc-11111111" },
      { id = "vpc-22222222", region = "us-west-2" },
      { id = "vpc-33333333", region = "eu-west-1" },
    ]
  }

  # The map is keyed by vpc id; assert each attachment uses its own region.
  assert {
    condition = anytrue([
      for v in aws_route53_zone.private.vpc :
      v.vpc_id == "vpc-11111111" && v.vpc_region == "us-east-1"
    ])
    error_message = "vpc-11111111 should use var.region (us-east-1) as its vpc_region"
  }

  assert {
    condition = anytrue([
      for v in aws_route53_zone.private.vpc :
      v.vpc_id == "vpc-22222222" && v.vpc_region == "us-west-2"
    ])
    error_message = "vpc-22222222 should use its own region (us-west-2), not var.region"
  }

  assert {
    condition = anytrue([
      for v in aws_route53_zone.private.vpc :
      v.vpc_id == "vpc-33333333" && v.vpc_region == "eu-west-1"
    ])
    error_message = "vpc-33333333 should use its own region (eu-west-1), not var.region"
  }
}
