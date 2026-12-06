output "alb_security_group_id" {
  description = "Security group ID for application load balancers"
  value       = aws_security_group.alb.id
}

output "prod_ec2_security_group_id" {
  description = "Security group ID for production EC2"
  value       = aws_security_group.prod_ec2.id
}

output "dr_ec2_security_group_id" {
  description = "Security group ID for DR EC2"
  value       = aws_security_group.dr_ec2.id
}

output "prod_rds_security_group_id" {
  description = "Security group ID for production RDS"
  value       = aws_security_group.prod_rds.id
}

output "dr_rds_security_group_id" {
  description = "Security group ID for DR RDS"
  value       = aws_security_group.dr_rds.id
}
