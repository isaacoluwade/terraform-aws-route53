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

run "public_zone_carries_module_tag" {
  command = plan

  assert {
    condition     = aws_route53_zone.public.tags["Module"] == "terraform-aws-route53"
    error_message = "public zone must carry Module=terraform-aws-route53 tag"
  }
}

run "private_zone_carries_module_tag" {
  command = plan

  assert {
    condition     = aws_route53_zone.private.tags["Module"] == "terraform-aws-route53"
    error_message = "private zone must carry Module=terraform-aws-route53 tag"
  }
}

run "public_zone_carries_project_environment_region_tags" {
  command = plan

  assert {
    condition     = aws_route53_zone.public.tags["Project"] == "test"
    error_message = "public zone must carry Project tag"
  }

  assert {
    condition     = aws_route53_zone.public.tags["Environment"] == "test"
    error_message = "public zone must carry Environment tag"
  }

  assert {
    condition     = aws_route53_zone.public.tags["Region"] == "us-east-1"
    error_message = "public zone must carry Region tag"
  }

  assert {
    condition     = aws_route53_zone.public.tags["ManagedBy"] == "terraform"
    error_message = "public zone must carry ManagedBy=terraform tag"
  }
}

run "public_zone_name_tag_matches_input" {
  command = plan

  assert {
    condition     = aws_route53_zone.public.tags["Name"] == "test.example.com"
    error_message = "public zone Name tag should echo the public_zone_name input"
  }
}

run "consumer_tags_do_not_override_spine" {
  command = plan

  variables {
    tags = {
      Module = "evil-override"
      Owner  = "platform-team"
    }
  }

  assert {
    condition     = aws_route53_zone.public.tags["Module"] == "terraform-aws-route53"
    error_message = "consumer tags must not override the Module tag from the spine"
  }

  assert {
    condition     = aws_route53_zone.public.tags["Owner"] == "platform-team"
    error_message = "consumer-provided non-spine tags must be applied"
  }
}

run "dr_zone_carries_module_tag" {
  command = plan

  variables {
    dr_zone_name = "dr.test.example.com"
  }

  assert {
    condition     = aws_route53_zone.dr[0].tags["Module"] == "terraform-aws-route53"
    error_message = "DR zone must carry Module=terraform-aws-route53 tag"
  }
}
