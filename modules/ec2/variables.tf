variable "project_name" {
  description = "Project name for EC2 resources"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB"
  type        = number
}

variable "wordpress_template_path" {
  description = "Path to WordPress user data template"
  type        = string
}

variable "instances" {
  description = "Production and DR EC2 configurations"

  type = map(object({
    subnet_id             = string
    security_group_id     = string
    instance_profile_name = string
    db_address            = string
    db_port               = number
    db_name               = string
    db_secret_arn         = string
    domain_name           = string
  }))
}

# ==================================================
# WordPress File Synchronization Variables
# ==================================================

variable "media_bucket_name" {
  description = "S3 bucket for WordPress media files"
  type        = string
}

variable "backup_bucket_name" {
  description = "S3 bucket for application and database backups"
  type        = string
}

variable "sync_scripts_path" {
  description = "Directory containing synchronization scripts"
  type        = string
}

variable "enable_file_sync" {
  description = "Enable synchronization during EC2 bootstrap"
  type        = bool
  default     = false
}

# ==================================================
# Database Synchronization Configuration
# ==================================================

variable "enable_db_sync" {
  description = "Enable database synchronization at EC2 bootstrap"
  type        = bool
  default     = false
}


