variable "project" {
  type        = string
  description = "Project / platform name. Drives primary_name and the Project tag on every resource. Lowercase letters, digits, and hyphens only; 3-12 characters."

  validation {
    condition     = can(regex("^[a-z0-9-]{3,12}$", var.project))
    error_message = "project must be 3-12 chars, lowercase letters, digits, and hyphens only."
  }
}

variable "environment" {
  type        = string
  description = "Deployment environment (dev, staging, prod, ci-*). Drives primary_name and the Environment tag. Lowercase letters, digits, and hyphens only."

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.environment))
    error_message = "environment must be lowercase letters, digits, and hyphens only."
  }
}

variable "region" {
  type        = string
  description = "Primary AWS region (e.g. us-east-1). Used as the default vpc_region for any VPC attachment entry that does not set its own region."

  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]+$", var.region))
    error_message = "region must look like 'us-east-1', 'eu-west-2', etc."
  }
}

variable "public_zone_name" {
  type        = string
  description = "FQDN for the public hosted zone (e.g., 'platform.example.com'). Must be lowercase."

  validation {
    condition     = can(regex("^([a-z0-9-]+\\.)+[a-z]{2,}$", var.public_zone_name))
    error_message = "public_zone_name must be a valid lowercase FQDN."
  }
}

variable "private_zone_name" {
  type        = string
  description = "FQDN for the private hosted zone (e.g., 'platform.internal'). Must be lowercase."

  validation {
    condition     = can(regex("^([a-z0-9-]+\\.)+[a-z]{2,}$", var.private_zone_name))
    error_message = "private_zone_name must be a valid lowercase FQDN."
  }
}

variable "vpc_ids" {
  type = list(object({
    id     = string
    region = optional(string)
  }))
  description = <<-EOT
    VPCs the private zone is attached to. Each entry is an object with:
      - id     (string, required): the VPC ID, e.g. "vpc-12345678".
      - region (string, optional): the AWS region of that VPC; defaults to var.region
        when omitted. Set this explicitly for VPCs that live in regions other than
        the module's primary region — Route 53 needs the VPC's actual region for
        the association to succeed.
  EOT

  validation {
    condition     = length(var.vpc_ids) >= 1
    error_message = "at least one VPC must be passed for the private zone attachment."
  }

  validation {
    condition = alltrue([
      for v in var.vpc_ids : can(regex("^vpc-[0-9a-f]{8,17}$", v.id))
    ])
    error_message = "every vpc_ids entry must have an id that looks like 'vpc-<hex>'."
  }

  validation {
    condition = alltrue([
      for v in var.vpc_ids : v.region == null || can(regex("^[a-z]{2}-[a-z]+-[0-9]+$", v.region))
    ])
    error_message = "vpc_ids[*].region must be null or a valid AWS region like 'us-east-1'."
  }
}

variable "dr_zone_name" {
  type        = string
  description = "FQDN for an optional DR public hosted zone. When set, the module creates a hosted zone via the aws.dr aliased provider; the DR region is whatever the aws.dr provider is configured for."
  default     = null

  validation {
    condition     = var.dr_zone_name == null || can(regex("^([a-z0-9-]+\\.)+[a-z]{2,}$", var.dr_zone_name))
    error_message = "dr_zone_name must be null or a valid lowercase FQDN."
  }
}

variable "tags" {
  type        = map(string)
  description = "Additional tags to merge with the module's default tag spine. Keys that conflict with the spine are overridden by the spine."
  default     = {}
}
