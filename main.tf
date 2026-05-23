locals {
  region_code = format(
    "%s%s",
    substr(replace(var.region, "-", ""), 0, length(replace(var.region, "-", "")) - 1),
    substr(var.region, length(var.region) - 1, 1),
  )

  primary_name = "${var.project}-${var.environment}-${local.region_code}"

  module_version = trimspace(file("${path.module}/VERSION"))

  default_tags = {
    Project       = var.project
    Environment   = var.environment
    Region        = var.region
    ManagedBy     = "terraform"
    Module        = "terraform-aws-route53"
    ModuleVersion = local.module_version
  }

  tags = merge(var.tags, local.default_tags)

  # Normalize var.vpc_ids into a map keyed by VPC id, with region defaulted to
  # var.region when the consumer did not specify one. This drives the dynamic
  # "vpc" block on the private zone and is the C-02 fix — each entry's region
  # is used per-attachment, no hardcoded var.region.
  vpc_attachments = {
    for v in var.vpc_ids :
    v.id => {
      id     = v.id
      region = coalesce(v.region, var.region)
    }
  }
}

# --------------------------------------------------------------------------
# Public hosted zone
# --------------------------------------------------------------------------

resource "aws_route53_zone" "public" {
  name    = var.public_zone_name
  comment = "Public zone for ${local.primary_name}"

  tags = merge(local.tags, {
    Name = var.public_zone_name
    Type = "public"
  })
}

# --------------------------------------------------------------------------
# Private hosted zone, attached to one or more VPCs
# --------------------------------------------------------------------------

resource "aws_route53_zone" "private" {
  name    = var.private_zone_name
  comment = "Private zone for ${local.primary_name}"

  # C-02 fix: each VPC attachment uses its own region (defaulted to var.region
  # when the consumer didn't set one). Previously vpc_region was hardcoded to
  # var.region for every attachment, breaking multi-region private zones.
  dynamic "vpc" {
    for_each = local.vpc_attachments

    content {
      vpc_id     = vpc.value.id
      vpc_region = vpc.value.region
    }
  }

  tags = merge(local.tags, {
    Name = var.private_zone_name
    Type = "private"
  })
}

# --------------------------------------------------------------------------
# Optional DR public hosted zone (lives in the aws.dr provider's region)
# --------------------------------------------------------------------------

# C-01 fix: var.dr_region was removed. The DR region is whatever the aws.dr
# aliased provider is configured for; declaring a separate var.dr_region was
# misleading because it never actually drove the resource's region. See README.
resource "aws_route53_zone" "dr" {
  count = var.dr_zone_name != null ? 1 : 0

  provider = aws.dr

  name    = var.dr_zone_name
  comment = "DR zone for ${local.primary_name}"

  tags = merge(local.tags, {
    Name = var.dr_zone_name
    Type = "public-dr"
  })
}
