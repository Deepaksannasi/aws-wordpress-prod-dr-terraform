# ==================================================
# Database configuration
# ==================================================

locals {
  databases = {
    prod = {
      db_name           = "proddb"
      availability_zone = var.prod_availability_zone
      security_group_id = var.prod_rds_security_group_id
      role              = "Production"
    }

    dr = {
      db_name           = "drdb"
      availability_zone = var.dr_availability_zone
      security_group_id = var.dr_rds_security_group_id
      role              = "DisasterRecovery"
    }
  }
}


# ==================================================
# RDS DB subnet group
# ==================================================

resource "aws_db_subnet_group" "main" {
  name = "${var.project_name}-${var.environment}-db-subnet-group"

  description = "Private subnet group for WordPress databases"

  subnet_ids = var.private_subnet_ids

  tags = {
    Name = "${var.project_name}-${var.environment}-db-subnet-group"
  }
}


# ==================================================
# Production and DR RDS instances
# ==================================================

resource "aws_db_instance" "main" {
  for_each = local.databases

  identifier           = "${var.project_name}-${var.environment}-${each.key}-db"
  parameter_group_name = aws_db_parameter_group.main.name

  # Database engine

  engine         = "mysql"
  engine_version = var.db_engine_version
  instance_class = var.db_instance_class

  # Database storage

  allocated_storage = var.db_allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  # Database configuration

  db_name  = each.value.db_name
  username = var.db_master_username
  port     = 3306

  # AWS-managed database password

  manage_master_user_password = true

  # Network configuration

  db_subnet_group_name = aws_db_subnet_group.main.name

  vpc_security_group_ids = [
    each.value.security_group_id
  ]

  availability_zone   = each.value.availability_zone
  publicly_accessible = false
  multi_az            = false

  # Automated backups

  backup_retention_period = var.backup_retention_period
  backup_window           = "18:30-19:00"

  # Maintenance configuration

  maintenance_window         = "sun:19:30-sun:20:00"
  auto_minor_version_upgrade = true
  apply_immediately          = false

  # Monitoring and authentication

  monitoring_interval                 = 0
  iam_database_authentication_enabled = false

  # Deletion configuration

  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = true
  final_snapshot_identifier = "${var.project_name}-${var.environment}-${each.key}-final"

  copy_tags_to_snapshot    = true
  delete_automated_backups = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-${each.key}-db"
    Role        = each.value.role
    Application = "WordPress"
    Tier        = "Database"
  }
}


resource "aws_db_parameter_group" "main" {
  name        = "${var.project_name}-${var.environment}-mysql84"
  family      = "mysql8.4"
  description = "Require secure MySQL database connections"

  parameter {
    name         = "require_secure_transport"
    value        = "1"
    apply_method = "immediate"
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-mysql84"
  }
}
