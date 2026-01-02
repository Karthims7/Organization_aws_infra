# Backend configuration template
# This file contains the backend configuration that will be used
# Copy and customize for each account/workspace

terraform {
  backend "s3" {
    # These values should be customized per account
    bucket         = "terraform-state-bucket-shared-services"
    key            = "enterprise-infrastructure/${terraform.workspace}/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks-shared-services"
    encrypt        = true

    # Cross-account access
    role_arn = "arn:aws:iam::SHARED_SERVICES_ACCOUNT_ID:role/TerraformBackendRole"
  }
}
