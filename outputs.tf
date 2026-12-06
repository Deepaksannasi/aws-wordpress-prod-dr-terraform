output "vpc_id" {
  description = "WordPress VPC ID"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "WordPress VPC CIDR"
  value       = module.vpc.vpc_cidr
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = module.vpc.internet_gateway_id
}

output "public_route_table_id" {
  description = "Public route table ID"
  value       = module.vpc.public_route_table_id
}

output "private_route_table_id" {
  description = "Private route table ID"
  value       = module.vpc.private_route_table_id
}





# Security Group Outputs

output "alb_security_group_id" {
  description = "ALB security group ID"
  value       = module.security_group.alb_security_group_id
}

output "prod_ec2_security_group_id" {
  description = "Production EC2 security group ID"
  value       = module.security_group.prod_ec2_security_group_id
}

output "dr_ec2_security_group_id" {
  description = "DR EC2 security group ID"
  value       = module.security_group.dr_ec2_security_group_id
}

output "prod_rds_security_group_id" {
  description = "Production RDS security group ID"
  value       = module.security_group.prod_rds_security_group_id
}

output "dr_rds_security_group_id" {
  description = "DR RDS security group ID"
  value       = module.security_group.dr_rds_security_group_id
}



# Route 53 Outputs

output "hosted_zone_id" {
  description = "Route 53 hosted zone ID"
  value       = module.route53.hosted_zone_id
}

output "name_servers" {
  description = "Nameservers to configure in GoDaddy"
  value       = module.route53.name_servers
}

output "domain_name" {
  description = "WordPress registered domain"
  value       = module.route53.domain_name
}


# ACM Outputs

output "certificate_arn" {
  description = "Validated ACM certificate ARN"
  value       = module.acm.certificate_arn
}

output "certificate_domain_name" {
  description = "Primary ACM certificate domain"
  value       = module.acm.certificate_domain_name
}

output "certificate_sans" {
  description = "Additional ACM certificate domains"
  value       = module.acm.certificate_sans
}

output "validation_record_fqdns" {
  description = "ACM DNS validation records"
  value       = module.acm.validation_record_fqdns
}

# S3 Outputs

output "media_bucket_name" {
  description = "WordPress media bucket name"
  value       = module.s3.media_bucket_name
}

output "media_bucket_arn" {
  description = "WordPress media bucket ARN"
  value       = module.s3.media_bucket_arn
}

output "backup_bucket_name" {
  description = "WordPress backup bucket name"
  value       = module.s3.backup_bucket_name
}

output "backup_bucket_arn" {
  description = "WordPress backup bucket ARN"
  value       = module.s3.backup_bucket_arn
}

# IAM Outputs

output "prod_role_name" {
  description = "Production IAM role name"
  value       = module.iam.prod_role_name
}

output "prod_role_arn" {
  description = "Production IAM role ARN"
  value       = module.iam.prod_role_arn
}

output "dr_role_name" {
  description = "DR IAM role name"
  value       = module.iam.dr_role_name
}

output "dr_role_arn" {
  description = "DR IAM role ARN"
  value       = module.iam.dr_role_arn
}

output "prod_instance_profile_name" {
  description = "Production EC2 instance profile"
  value       = module.iam.prod_instance_profile_name
}

output "dr_instance_profile_name" {
  description = "DR EC2 instance profile"
  value       = module.iam.dr_instance_profile_name
}

output "prod_s3_policy_arn" {
  description = "Production custom S3 policy ARN"
  value       = module.iam.prod_s3_policy_arn
}

output "dr_s3_policy_arn" {
  description = "DR custom S3 policy ARN"
  value       = module.iam.dr_s3_policy_arn
}

# Production RDS Outputs

output "prod_db_identifier" {
  description = "Production RDS identifier"
  value       = module.rds.prod_db_identifier
}

output "prod_db_address" {
  description = "Production RDS hostname"
  value       = module.rds.prod_db_address
}

output "prod_db_endpoint" {
  description = "Production RDS endpoint"
  value       = module.rds.prod_db_endpoint
}

output "prod_db_name" {
  description = "Production database name"
  value       = module.rds.prod_db_name
}

output "prod_db_secret_arn" {
  description = "Production database secret ARN"
  value       = module.rds.prod_db_secret_arn
}


# Disaster Recovery RDS Outputs

output "dr_db_identifier" {
  description = "DR RDS identifier"
  value       = module.rds.dr_db_identifier
}

output "dr_db_address" {
  description = "DR RDS hostname"
  value       = module.rds.dr_db_address
}

output "dr_db_endpoint" {
  description = "DR RDS endpoint"
  value       = module.rds.dr_db_endpoint
}

output "dr_db_name" {
  description = "DR database name"
  value       = module.rds.dr_db_name
}

output "dr_db_secret_arn" {
  description = "DR database secret ARN"
  value       = module.rds.dr_db_secret_arn
}


# Common RDS Outputs

output "db_port" {
  description = "MySQL database port"
  value       = module.rds.db_port
}

output "db_subnet_group_name" {
  description = "RDS subnet group name"
  value       = module.rds.db_subnet_group_name
}

# EC2 Outputs

output "prod_instance_id" {
  description = "Production EC2 instance ID"
  value       = module.ec2.prod_instance_id
}

output "dr_instance_id" {
  description = "DR EC2 instance ID"
  value       = module.ec2.dr_instance_id
}

output "prod_private_ip" {
  description = "Production EC2 private IP"
  value       = module.ec2.prod_private_ip
}

output "dr_private_ip" {
  description = "DR EC2 private IP"
  value       = module.ec2.dr_private_ip
}

output "prod_public_ip" {
  description = "Production EC2 public IP"
  value       = module.ec2.prod_public_ip
}

output "dr_public_ip" {
  description = "DR EC2 public IP"
  value       = module.ec2.dr_public_ip
}

output "ami_id" {
  description = "Amazon Linux 2023 AMI ID"
  value       = module.ec2.ami_id
}

# ==================================================
# Production ALB Outputs
# ==================================================

output "prod_alb_arn" {
  description = "Production ALB ARN"
  value       = module.alb.prod_alb_arn
}

output "prod_alb_dns_name" {
  description = "Production ALB DNS name"
  value       = module.alb.prod_alb_dns_name
}

output "prod_alb_zone_id" {
  description = "Production ALB canonical hosted zone ID"
  value       = module.alb.prod_alb_zone_id
}

output "prod_target_group_arn" {
  description = "Production target group ARN"
  value       = module.alb.prod_target_group_arn
}

output "prod_http_listener_arn" {
  description = "Production HTTP listener ARN"
  value       = module.alb.prod_http_listener_arn
}

output "prod_https_listener_arn" {
  description = "Production HTTPS listener ARN"
  value       = module.alb.prod_https_listener_arn
}


# ==================================================
# DR ALB Outputs
# ==================================================

output "dr_alb_arn" {
  description = "DR ALB ARN"
  value       = module.alb.dr_alb_arn
}

output "dr_alb_dns_name" {
  description = "DR ALB DNS name"
  value       = module.alb.dr_alb_dns_name
}

output "dr_alb_zone_id" {
  description = "DR ALB canonical hosted zone ID"
  value       = module.alb.dr_alb_zone_id
}

output "dr_target_group_arn" {
  description = "DR target group ARN"
  value       = module.alb.dr_target_group_arn
}

output "dr_http_listener_arn" {
  description = "DR HTTP listener ARN"
  value       = module.alb.dr_http_listener_arn
}

output "dr_https_listener_arn" {
  description = "DR HTTPS listener ARN"
  value       = module.alb.dr_https_listener_arn
}

# ==================================================
# Production DNS Outputs
# ==================================================

output "prod_record_fqdn" {
  description = "Production DNS FQDN"
  value       = module.route53_records.prod_record_fqdn
}

output "prod_record_name" {
  description = "Production DNS record name"
  value       = module.route53_records.prod_record_name
}

output "prod_website_url" {
  description = "Production WordPress website URL"
  value       = module.route53_records.prod_website_url
}


# ==================================================
# DR DNS Outputs
# ==================================================

output "dr_record_fqdn" {
  description = "DR DNS FQDN"
  value       = module.route53_records.dr_record_fqdn
}

output "dr_record_name" {
  description = "DR DNS record name"
  value       = module.route53_records.dr_record_name
}

output "dr_website_url" {
  description = "DR WordPress website URL"
  value       = module.route53_records.dr_website_url
}

output "file_sync_auto_enabled" {
  description = "Whether file synchronization starts automatically at bootstrap"
  value       = var.enable_file_sync
}

output "file_sync_interval" {
  description = "Configured file synchronization cron interval"
  value       = "Every 2 minutes"
}

output "file_sync_script_directory" {
  description = "Synchronization script location on EC2"
  value       = "/opt/wordpress-sync"
}

output "file_sync_log_directory" {
  description = "Synchronization log location on EC2"
  value       = "/var/log/wordpress-sync"
}

output "db_sync_auto_enabled" {
  description = "Whether database synchronization starts at bootstrap"
  value       = var.enable_db_sync
}

output "db_backup_schedule" {
  description = "Production database backup cron schedule"
  value       = "*/2 * * * *"
}

output "db_restore_schedule" {
  description = "DR database restoration cron schedule"
  value       = "1-59/2 * * * *"
}

output "db_sync_backup_prefix" {
  description = "S3 database backup prefix"
  value       = "database/backups/"
}

output "db_sync_manifest_uri" {
  description = "S3 location of latest database backup manifest"
  value       = "s3://${module.s3.backup_bucket_name}/database/latest.json"
}

output "db_sync_state_directory" {
  description = "Database synchronization state directory"
  value       = "/var/lib/wordpress-sync/database"
}

output "db_sync_log_directory" {
  description = "Database synchronization log directory"
  value       = "/var/log/wordpress-sync"
}

output "compressed_user_data_sizes" {
  description = "Production and DR compressed user data sizes"

  value = module.ec2.compressed_user_data_sizes
}
