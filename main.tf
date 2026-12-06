# VPC Module

module "vpc" {
  source = "./modules/vpc"

  project_name    = var.project_name
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
}

# Security Group Module

module "security_group" {
  source = "./modules/security-group"

  project_name     = var.project_name
  vpc_id           = module.vpc.vpc_id
  alb_ingress_cidr = var.alb_ingress_cidr
}

# Route 53 Module

module "route53" {
  source = "./modules/route53"

  domain_name  = var.domain_name
  project_name = var.project_name
}


# ACM Module

module "acm" {
  source = "./modules/acm"

  domain_name    = var.domain_name
  hosted_zone_id = module.route53.hosted_zone_id
  project_name   = var.project_name
}


# S3 Module

module "s3" {
  source = "./modules/s3"

  project_name  = var.project_name
  environment   = var.environment
  bucket_suffix = var.bucket_suffix

  noncurrent_version_retention_days = var.noncurrent_version_retention_days

  database_backup_retention_days = var.database_backup_retention_days
}

# IAM Module

module "iam" {
  source = "./modules/iam"

  project_name = var.project_name
  environment  = var.environment

  media_bucket_arn  = module.s3.media_bucket_arn
  backup_bucket_arn = module.s3.backup_bucket_arn
}

# ==================================================
# RDS Module
# ==================================================

module "rds" {
  source = "./modules/rds"

  project_name = var.project_name
  environment  = var.environment

  private_subnet_ids = values(
    module.vpc.private_subnet_ids
  )

  prod_rds_security_group_id = module.security_group.prod_rds_security_group_id

  dr_rds_security_group_id = module.security_group.dr_rds_security_group_id

  prod_availability_zone = var.private_subnets["private-1"].availability_zone

  dr_availability_zone = var.private_subnets["private-2"].availability_zone

  db_engine_version    = var.db_engine_version
  db_instance_class    = var.db_instance_class
  db_allocated_storage = var.db_allocated_storage
  db_master_username   = var.db_master_username

  backup_retention_period = var.backup_retention_period

  deletion_protection = var.db_deletion_protection
}

# ==================================================
# RDS Secrets Manager IAM permissions
# ==================================================

locals {
  database_secret_access = {
    prod = {
      role_name  = module.iam.prod_role_name
      secret_arn = module.rds.prod_db_secret_arn
    }

    dr = {
      role_name  = module.iam.dr_role_name
      secret_arn = module.rds.dr_db_secret_arn
    }
  }
}


data "aws_iam_policy_document" "database_secret_access" {
  for_each = local.database_secret_access

  statement {
    sid    = "ReadOwnDatabaseSecret"
    effect = "Allow"

    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]

    resources = [
      each.value.secret_arn
    ]
  }
}


resource "aws_iam_role_policy" "database_secret_access" {
  for_each = local.database_secret_access

  name = "${var.project_name}-${var.environment}-${each.key}-db-secret-policy"

  role = each.value.role_name

  policy = data.aws_iam_policy_document.database_secret_access[each.key].json
}

# ==================================================
# EC2 Module
# ==================================================

module "ec2" {
  source = "./modules/ec2"

  project_name = var.project_name
  environment  = var.environment
  aws_region   = var.aws_region

  instance_type    = var.ec2_instance_type
  root_volume_size = var.ec2_root_volume_size

  wordpress_template_path = "${path.root}/scripts/wordpress-install.sh.tftpl"
  media_bucket_name       = module.s3.media_bucket_name
  backup_bucket_name      = module.s3.backup_bucket_name

  sync_scripts_path = "${path.root}/scripts"

  enable_file_sync = var.enable_file_sync
  enable_db_sync   = var.enable_db_sync

  instances = {

    prod = {
      subnet_id = module.vpc.public_subnet_ids["public-1"]

      security_group_id = module.security_group.prod_ec2_security_group_id

      instance_profile_name = module.iam.prod_instance_profile_name

      db_address    = module.rds.prod_db_address
      db_port       = module.rds.db_port
      db_name       = module.rds.prod_db_name
      db_secret_arn = module.rds.prod_db_secret_arn

      domain_name = var.domain_name
    }

    dr = {
      subnet_id = module.vpc.public_subnet_ids["public-2"]

      security_group_id = module.security_group.dr_ec2_security_group_id

      instance_profile_name = module.iam.dr_instance_profile_name

      db_address    = module.rds.dr_db_address
      db_port       = module.rds.db_port
      db_name       = module.rds.dr_db_name
      db_secret_arn = module.rds.dr_db_secret_arn

      domain_name = "dr.${var.domain_name}"
    }
  }

  depends_on = [
    aws_iam_role_policy.database_secret_access
  ]

}

# ==================================================
# Application Load Balancer Module
# ==================================================

module "alb" {
  source = "./modules/alb"

  project_name = var.project_name
  environment  = var.environment

  vpc_id = module.vpc.vpc_id

  public_subnet_ids = values(
    module.vpc.public_subnet_ids
  )

  alb_security_group_id = module.security_group.alb_security_group_id

  certificate_arn = module.acm.certificate_arn

  health_check_path = var.alb_health_check_path

  ssl_policy = var.alb_ssl_policy

  enable_deletion_protection = var.alb_deletion_protection

  instances = {

    prod = {
      instance_id = module.ec2.prod_instance_id
    }

    dr = {
      instance_id = module.ec2.dr_instance_id
    }
  }
}

# ==================================================
# Route 53 Application DNS Records Module
# ==================================================

module "route53_records" {
  source = "./modules/route53-records"

  hosted_zone_id = module.route53.hosted_zone_id

  domain_name = var.domain_name

  evaluate_target_health = var.dns_evaluate_target_health

  alb_targets = {

    prod = {
      dns_name = module.alb.prod_alb_dns_name
      zone_id  = module.alb.prod_alb_zone_id
    }

    dr = {
      dns_name = module.alb.dr_alb_dns_name
      zone_id  = module.alb.dr_alb_zone_id
    }
  }

  depends_on = [
    module.alb
  ]
}


