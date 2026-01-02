# Main Terraform configuration for enterprise AWS setup
# This demonstrates best practices for AWS Control Tower multi-account management

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend configuration will be set per workspace
  # backend "s3" {}
}

# Provider configuration for cross-account access
provider "aws" {
  region = var.aws_region

  # Use assume role for cross-account access
  assume_role {
    role_arn = var.assume_role_arn
  }

  # Default tags for all resources
  default_tags {
    Environment = terraform.workspace
    ManagedBy   = "Terraform"
    Project     = "Enterprise-Infrastructure"
  }
}

# Data source to get current account info
data "aws_caller_identity" "current" {}

# Data source to get available availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Include modules based on account type
module "vpc" {
  source = "./modules/vpc"
  count  = var.create_vpc ? 1 : 0

  vpc_cidr           = var.vpc_cidr
  availability_zones = data.aws_availability_zones.available.names
  environment        = terraform.workspace
}

module "security" {
  source = "./modules/security"
  count  = var.create_security_groups ? 1 : 0

  vpc_id      = var.create_vpc ? module.vpc[0].vpc_id : var.existing_vpc_id
  environment = terraform.workspace
}

# Outputs for cross-account references
output "account_id" {
  description = "Current AWS Account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "vpc_id" {
  description = "VPC ID (if created)"
  value       = var.create_vpc ? module.vpc[0].vpc_id : null
}
