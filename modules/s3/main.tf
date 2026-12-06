# Retrieve current AWS account information

data "aws_caller_identity" "current" {}


# Define bucket names

locals {
  buckets = {
    media  = "${var.project_name}-${var.environment}-media-${data.aws_caller_identity.current.account_id}-${var.bucket_suffix}"
    backup = "${var.project_name}-${var.environment}-backup-${data.aws_caller_identity.current.account_id}-${var.bucket_suffix}"
  }
}


# Create S3 buckets

resource "aws_s3_bucket" "main" {
  for_each = local.buckets

  bucket        = each.value
  force_destroy = true

  tags = {
    Name        = each.value
    BucketRole  = each.key
    Application = "WordPress"
  }
}


# Enable S3 versioning

resource "aws_s3_bucket_versioning" "main" {
  for_each = aws_s3_bucket.main

  bucket = each.value.id

  versioning_configuration {
    status = "Enabled"
  }
}


# Configure server-side encryption

resource "aws_s3_bucket_server_side_encryption_configuration" "main" {
  for_each = aws_s3_bucket.main

  bucket = each.value.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}


# Block all public access

resource "aws_s3_bucket_public_access_block" "main" {
  for_each = aws_s3_bucket.main

  bucket = each.value.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# Configure object ownership

resource "aws_s3_bucket_ownership_controls" "main" {
  for_each = aws_s3_bucket.main

  bucket = each.value.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}


# Configure S3 lifecycle rules

resource "aws_s3_bucket_lifecycle_configuration" "main" {
  for_each = aws_s3_bucket.main

  bucket = each.value.id

  depends_on = [
    aws_s3_bucket_versioning.main
  ]

  # Remove previous object versions

  rule {
    id     = "expire-old-object-versions"
    status = "Enabled"

    filter {
      prefix = ""
    }

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_retention_days
    }
  }

  # Remove incomplete multipart uploads

  rule {
    id     = "abort-incomplete-uploads"
    status = "Enabled"

    filter {
      prefix = ""
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  # Remove expired delete markers

  rule {
    id     = "remove-expired-delete-markers"
    status = "Enabled"

    filter {
      prefix = ""
    }

    expiration {
      expired_object_delete_marker = true
    }
  }

  # Expire database backups in backup bucket only

  dynamic "rule" {
    for_each = each.key == "backup" ? [1] : []

    content {
      id     = "expire-database-backups"
      status = "Enabled"

      filter {
        prefix = "database/"
      }

      expiration {
        days = var.database_backup_retention_days
      }
    }
  }
}
