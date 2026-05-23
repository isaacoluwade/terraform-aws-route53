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

# Required by the module even when DR is not enabled (configuration_aliases),
# pointed at the primary region so the unused provider has a valid config.
provider "aws" {
  alias  = "dr"
  region = var.region
}

module "route53" {
  source = "../../"

  providers = {
    aws    = aws
    aws.dr = aws.dr
  }

  project     = var.project
  environment = var.environment
  region      = var.region

  public_zone_name  = "demo.example.invalid"
  private_zone_name = "demo.internal.invalid"

  vpc_ids = [
    { id = var.vpc_id },
  ]

  tags = {
    Owner = "platform-team"
  }
}
