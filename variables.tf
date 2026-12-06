variable "aws_region" {
  description = "AWS region for infrastructure deployment"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Name of the WordPress infrastructure project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnets" {
  description = "Public subnet configurations"

  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))
}

variable "private_subnets" {
  description = "Private subnet configurations"

  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))
}



variable "domain_name" {
  description = "Registered domain for WordPress application"
  type        = string
}


# S3 Variables

variable "bucket_suffix" {
  description = "Unique suffix for S3 bucket names"
  type        = string
}

variable "noncurrent_version_retention_days" {
  description = "Retention period for previous S3 object versions"
  type        = number
  default     = 7
}

variable "database_backup_retention_days" {
  description = "Retention period for database backups"
  type        = number
  default     = 7
}


# RDS Variables

variable "db_engine_version" {
  description = "MySQL engine version"
  type        = string
  default     = "8.4"
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "db_allocated_storage" {
  description = "Database storage in GiB"
  type        = number
  default     = 20
}

variable "db_master_username" {
  description = "RDS master username"
  type        = string
  default     = "wpadmin"
}

variable "backup_retention_period" {
  description = "RDS automated backup retention"
  type        = number
  default     = 7
}

variable "db_deletion_protection" {
  description = "Enable RDS deletion protection"
  type        = bool
  default     = true
}

# EC2 Variables

variable "ec2_instance_type" {
  description = "WordPress EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ec2_root_volume_size" {
  description = "EC2 root volume size in GiB"
  type        = number
  default     = 10
}

# ==================================================
# ALB Variables
# ==================================================

variable "alb_health_check_path" {
  description = "Application Load Balancer health check path"
  type        = string
  default     = "/healthy.html"
}

variable "alb_ssl_policy" {
  description = "HTTPS listener TLS security policy"
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}

variable "alb_deletion_protection" {
  description = "Enable deletion protection for ALBs"
  type        = bool
  default     = false
}

# ==================================================
# Route 53 DNS Record Variables
# ==================================================

variable "dns_evaluate_target_health" {
  description = "Evaluate ALB health for Route 53 aliases"
  type        = bool
  default     = true
}

# ==================================================
# WordPress Synchronization Configuration
# ==================================================

variable "enable_file_sync" {
  description = "Enable automatic WordPress file synchronization"
  type        = bool
  default     = false
}

# ==================================================
# Database Synchronization
# ==================================================

variable "enable_db_sync" {
  description = "Enable automated database synchronization at bootstrap"
  type        = bool
  default     = false
}

variable "alb_ingress_cidr" {
  description = "Trusted administrator IPv4 CIDR"
  type        = string
}
