variable "project_name" {
  description = "Project name for IAM resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "media_bucket_arn" {
  description = "ARN of the WordPress media S3 bucket"
  type        = string
}

variable "backup_bucket_arn" {
  description = "ARN of the WordPress backup S3 bucket"
  type        = string
}
