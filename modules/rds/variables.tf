variable "project_name" {
  description = "Project name for RDS resources"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for RDS"
  type        = list(string)
}

variable "prod_rds_security_group_id" {
  description = "Production RDS security group ID"
  type        = string
}

variable "dr_rds_security_group_id" {
  description = "DR RDS security group ID"
  type        = string
}

variable "prod_availability_zone" {
  description = "Production database availability zone"
  type        = string
}

variable "dr_availability_zone" {
  description = "DR database availability zone"
  type        = string
}

variable "db_engine_version" {
  description = "MySQL engine version"
  type        = string
}

variable "db_instance_class" {
  description = "RDS database instance class"
  type        = string
}

variable "db_allocated_storage" {
  description = "Database storage in GiB"
  type        = number
}

variable "db_master_username" {
  description = "RDS master database username"
  type        = string
}

variable "backup_retention_period" {
  description = "Automated backup retention in days"
  type        = number
}

variable "deletion_protection" {
  description = "Protect RDS instances from deletion"
  type        = bool
}
