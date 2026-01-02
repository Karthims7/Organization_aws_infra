# Variables for enterprise Terraform configuration

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "assume_role_arn" {
  description = "ARN of the IAM role to assume for cross-account access"
  type        = string
  validation {
    condition     = can(regex("^arn:aws:iam::[0-9]+:role/", var.assume_role_arn))
    error_message = "Must be a valid IAM role ARN."
  }
}

variable "create_vpc" {
  description = "Whether to create a VPC in this account"
  type        = bool
  default     = true
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "Must be a valid CIDR block."
  }
}

variable "create_security_groups" {
  description = "Whether to create security groups"
  type        = bool
  default     = true
}

variable "existing_vpc_id" {
  description = "ID of existing VPC if not creating a new one"
  type        = string
  default     = ""
}

# Environment-specific variables
variable "environment_configs" {
  description = "Configuration map for different environments/accounts"
  type = map(object({
    vpc_cidr     = optional(string, "10.0.0.0/16")
    create_vpc   = optional(bool, true)
    assume_role  = string
  }))
  default = {
    dev = {
      vpc_cidr    = "10.10.0.0/16"
      create_vpc  = true
      assume_role = "arn:aws:iam::123456789012:role/TerraformExecutionRole"
    }
    staging = {
      vpc_cidr    = "10.20.0.0/16"
      create_vpc  = true
      assume_role = "arn:aws:iam::123456789013:role/TerraformExecutionRole"
    }
    prod = {
      vpc_cidr    = "10.30.0.0/16"
      create_vpc  = true
      assume_role = "arn:aws:iam::123456789014:role/TerraformExecutionRole"
    }
  }
}
