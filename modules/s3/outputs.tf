output "media_bucket_name" {
  description = "S3 bucket for WordPress media"
  value       = aws_s3_bucket.main["media"].id
}

output "media_bucket_arn" {
  description = "ARN of WordPress media bucket"
  value       = aws_s3_bucket.main["media"].arn
}

output "backup_bucket_name" {
  description = "S3 bucket for application and database backups"
  value       = aws_s3_bucket.main["backup"].id
}

output "backup_bucket_arn" {
  description = "ARN of WordPress backup bucket"
  value       = aws_s3_bucket.main["backup"].arn
}
