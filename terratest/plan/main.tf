provider "aws" {
  region = var.region
}

provider "aws" {
  alias  = "dr"
  region = coalesce(var.dr_region, var.region)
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

  public_zone_name  = var.public_zone_name
  private_zone_name = var.private_zone_name

  vpc_ids = var.vpc_ids

  dr_zone_name = var.dr_zone_name

  tags = {
    Owner = "ci-terratest"
  }
}
