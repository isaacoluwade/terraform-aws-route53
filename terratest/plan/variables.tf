variable "project" {
  type        = string
  description = "Project name passed through to the module."
  default     = "tt"
}

variable "environment" {
  type        = string
  description = "Environment name passed through to the module."
}

variable "region" {
  type        = string
  description = "Primary AWS region."
  default     = "us-east-1"
}

variable "dr_region" {
  type        = string
  description = "Optional DR region; used to point the aws.dr provider when set."
  default     = null
}

variable "public_zone_name" {
  type        = string
  description = "Public hosted zone FQDN."
}

variable "private_zone_name" {
  type        = string
  description = "Private hosted zone FQDN."
}

variable "vpc_ids" {
  type = list(object({
    id     = string
    region = optional(string)
  }))
  description = "VPC attachment entries passed through to the module."
}

variable "dr_zone_name" {
  type        = string
  description = "Optional DR hosted zone FQDN."
  default     = null
}
