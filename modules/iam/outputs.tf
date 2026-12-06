# Production IAM role outputs

output "prod_role_name" {
  description = "Production EC2 IAM role name"
  value       = aws_iam_role.main["prod"].name
}

output "prod_role_arn" {
  description = "Production EC2 IAM role ARN"
  value       = aws_iam_role.main["prod"].arn
}


# DR IAM role outputs

output "dr_role_name" {
  description = "DR EC2 IAM role name"
  value       = aws_iam_role.main["dr"].name
}

output "dr_role_arn" {
  description = "DR EC2 IAM role ARN"
  value       = aws_iam_role.main["dr"].arn
}


# Instance profile outputs

output "prod_instance_profile_name" {
  description = "Production EC2 instance profile name"
  value       = aws_iam_instance_profile.main["prod"].name
}

output "dr_instance_profile_name" {
  description = "DR EC2 instance profile name"
  value       = aws_iam_instance_profile.main["dr"].name
}


# Custom S3 policy outputs

output "prod_s3_policy_arn" {
  description = "Production S3 access policy ARN"
  value       = aws_iam_policy.s3["prod"].arn
}

output "dr_s3_policy_arn" {
  description = "DR S3 access policy ARN"
  value       = aws_iam_policy.s3["dr"].arn
}
