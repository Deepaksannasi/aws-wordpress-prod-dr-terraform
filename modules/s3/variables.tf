variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "bucket_suffix" {
  description = "Unique suffix for S3 bucket names"
  type        = string

  validation {
    condition = can(
      regex("^[a-z0-9]{3,12}$", var.bucket_suffix)
    )

    error_message = "Bucket suffix must contain 3 to 12 lowercase letters or numbers."
  }
}

variable "noncurrent_version_retention_days" {
  description = "Retention period for previous object versions"
  type        = number
  default     = 7
}

variable "database_backup_retention_days" {
  description = "Retention period for database backups"
  type        = number
  default     = 7
}

