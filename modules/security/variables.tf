variable "vpc_id" {
  description = "ID of the VPC where security groups will be created"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod, etc.)"
  type        = string
}

variable "allow_ssh_from_cidr_blocks" {
  description = "List of CIDR blocks allowed to SSH into EC2 instances"
  type        = list(string)
  default     = ["10.0.0.0/8"]  # Default to private networks
}

variable "database_port" {
  description = "Port for database connections"
  type        = number
  default     = 5432  # PostgreSQL default
  validation {
    condition     = var.database_port > 0 && var.database_port <= 65535
    error_message = "Database port must be between 1 and 65535."
  }
}

variable "allow_db_from_lambda" {
  description = "Whether to allow database access from Lambda functions"
  type        = bool
  default     = false
}

variable "create_redis_security_group" {
  description = "Whether to create security group for Redis/ElastiCache"
  type        = bool
  default     = false
}

variable "allow_redis_from_lambda" {
  description = "Whether to allow Redis access from Lambda functions"
  type        = bool
  default     = false
}
