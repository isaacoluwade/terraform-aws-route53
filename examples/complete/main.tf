terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

provider "aws" {
  alias  = "dr"
  region = var.dr_region
}

# Exercises the DR zone and multi-region private zone attachment.
# Demonstrates the C-02 fix: the second VPC entry uses an explicit region
# (var.dr_region) rather than inheriting var.region, so the private zone
# correctly attaches across regions.
module "route53" {
  source = "../../"

  providers = {
    aws    = aws
    aws.dr = aws.dr
  }

  project     = var.project
  environment = var.environment
  region      = var.region

  public_zone_name  = "complete.example.invalid"
  private_zone_name = "complete.internal.invalid"

  vpc_ids = [
    { id = var.primary_vpc_id }, # region defaults to var.region
    { id = var.dr_vpc_id, region = var.dr_region },
  ]

  dr_zone_name = "dr.complete.example.invalid"

  tags = {
    Owner      = "platform-team"
    Compliance = "sox"
  }
}
