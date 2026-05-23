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
  description = "AWS region."
  default     = "us-east-1"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID to attach the private zone to. In a real consumer this would be module.vpc.vpc_id."
}
