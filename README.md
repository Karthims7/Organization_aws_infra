# Enterprise Terraform Infrastructure

This repository contains Terraform configurations for managing enterprise-level AWS infrastructure across multiple accounts using AWS Control Tower.

## Architecture Overview

- **AWS Control Tower**: Multi-account governance and landing zone
- **Terraform Workspaces**: Environment isolation (dev, staging, prod)
- **S3 Backend**: Centralized state management with DynamoDB locking
- **Cross-Account Access**: IAM roles for secure account switching
- **Modular Design**: Reusable modules for VPC, security groups, etc.

## Prerequisites

1. **AWS Control Tower Setup**: Landing zone deployed with organizational accounts
2. **IAM Roles**: Cross-account execution roles in each account
3. **S3 Bucket**: For Terraform state storage (shared services account)
4. **DynamoDB Table**: For state locking (shared services account)

## Directory Structure

```
myterraform/
├── main.tf                 # Main configuration with provider setup
├── variables.tf            # Global variables and validation
├── backend.tf              # Backend configuration template
├── dev.tfvars             # Development environment variables
├── staging.tfvars         # Staging environment variables
├── prod.tfvars            # Production environment variables
├── modules/
│   ├── vpc/               # VPC module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── security/          # Security groups module
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── .github/
    └── workflows/
        └── terraform.yml  # CI/CD pipeline
```

## Getting Started

### 1. Clone and Setup

```bash
cd myterraform
terraform init
```

### 2. Configure Backend

Update `backend.tf` with your actual account IDs and bucket names:

```hcl
terraform {
  backend "s3" {
    bucket         = "your-terraform-state-bucket"
    key            = "enterprise-infrastructure/${terraform.workspace}/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "your-terraform-locks-table"
    encrypt        = true
    role_arn       = "arn:aws:iam::SHARED_SERVICES_ACCOUNT_ID:role/TerraformBackendRole"
  }
}
```

### 3. Create Workspaces

```bash
# Create workspaces for each environment
terraform workspace new dev
terraform workspace new staging
terraform workspace new prod
```

### 4. Deploy Infrastructure

```bash
# Switch to desired workspace
terraform workspace select dev

# Plan deployment
terraform plan -var-file=dev.tfvars

# Apply changes
terraform apply -var-file=dev.tfvars
```

## IAM Setup

### Required Roles

1. **TerraformExecutionRole** (in each account):
   - Allows Terraform to manage resources
   - Assumed by your deployment pipeline

2. **TerraformBackendRole** (in shared services account):
   - Allows cross-account access to S3/DynamoDB
   - Trusted by TerraformExecutionRole

### Example IAM Policy for TerraformExecutionRole

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ec2:*",
        "vpc:*",
        "rds:*",
        "elasticache:*",
        "iam:*",
        "s3:*",
        "dynamodb:*"
      ],
      "Resource": "*"
    }
  ]
}
```

## Best Practices

### State Management
- Use S3 backend with DynamoDB locking
- Enable encryption for state files
- Never manually modify state files

### Security
- Use least privilege IAM policies
- Enable VPC endpoints for AWS services
- Implement resource tagging strategy
- Use AWS Control Tower guardrails

### Code Organization
- Modularize common components
- Use variables for environment-specific values
- Implement proper validation rules
- Document all resources and variables

### CI/CD
- Implement automated testing
- Use pull request plans for review
- Require approval for production deployments
- Implement drift detection

## Environment Management

Each environment (dev, staging, prod) has its own:
- Terraform workspace
- Variable file (.tfvars)
- Dedicated AWS account
- Isolated resources

## Troubleshooting

### Common Issues

1. **Backend Access Denied**
   - Verify IAM roles and trust relationships
   - Check bucket policies and permissions

2. **State Lock Issues**
   - Check DynamoDB table for stuck locks
   - Use `terraform force-unlock` if necessary

3. **Resource Conflicts**
   - Use `terraform import` for existing resources
   - Check resource dependencies

## Contributing

1. Create feature branch from `main`
2. Make changes and test locally
3. Submit pull request with detailed description
4. CI/CD will run plan automatically
5. Require approval for merge

## Support

For issues related to:
- AWS Control Tower: Check AWS documentation
- Terraform: Review HashiCorp docs
- CI/CD: Check GitHub Actions logs
