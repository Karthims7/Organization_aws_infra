output "alb_security_group_id" {
  description = "ID of the ALB security group"
  value       = aws_security_group.alb.id
}

output "ec2_security_group_id" {
  description = "ID of the EC2 security group"
  value       = aws_security_group.ec2.id
}

output "rds_security_group_id" {
  description = "ID of the RDS security group"
  value       = aws_security_group.rds.id
}

output "redis_security_group_id" {
  description = "ID of the Redis security group"
  value       = var.create_redis_security_group ? aws_security_group.redis[0].id : null
}

output "security_group_ids" {
  description = "Map of all created security group IDs"
  value = {
    alb   = aws_security_group.alb.id
    ec2   = aws_security_group.ec2.id
    rds   = aws_security_group.rds.id
    redis = var.create_redis_security_group ? aws_security_group.redis[0].id : null
  }
}
