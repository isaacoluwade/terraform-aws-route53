variable "project" {
  type        = string
  description = "Project name passed through to the module."
  default     = "mtkp"
}

variable "environment" {
  type        = string
  description = "Environment name passed through to the module."
  default     = "dev"
}

variable "region" {
  type        = string
  description = "Primary AWS region."
  default     = "us-east-1"
}

variable "dr_region" {
  type        = string
  description = "DR AWS region — drives both the aws.dr provider and the second VPC attachment's vpc_region."
  default     = "us-west-2"
}

variable "primary_vpc_id" {
  type        = string
  description = "VPC ID in the primary region to attach the private zone to."
}

variable "dr_vpc_id" {
  type        = string
  description = "VPC ID in the DR region to attach the private zone to."
}
