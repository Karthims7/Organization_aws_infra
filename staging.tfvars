# Staging environment configuration
aws_region = "us-east-1"
assume_role_arn = "arn:aws:iam::123456789013:role/TerraformExecutionRole"

create_vpc = true
vpc_cidr = "10.20.0.0/16"
create_security_groups = true
existing_vpc_id = ""

# Environment-specific overrides
environment_configs = {
  staging = {
    vpc_cidr = "10.20.0.0/16"
    create_vpc = true
    assume_role = "arn:aws:iam::123456789013:role/TerraformExecutionRole"
  }
}
