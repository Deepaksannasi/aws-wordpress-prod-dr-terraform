# ==================================================
# IAM role configuration
# ==================================================

locals {
  roles = {
    prod = "production"
    dr   = "disaster-recovery"
  }
}


# ==================================================
# EC2 trust policy
# ==================================================

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    sid     = "AllowEC2AssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}


# ==================================================
# Create Production and DR IAM roles
# ==================================================

resource "aws_iam_role" "main" {
  for_each = local.roles

  name = "${var.project_name}-${var.environment}-${each.key}-role"

  description = "IAM role for WordPress ${each.value} EC2"

  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name = "${var.project_name}-${var.environment}-${each.key}-role"
    Role = each.value
  }
}


# ==================================================
# Production S3 permissions
# ==================================================

data "aws_iam_policy_document" "prod_s3" {

  # Allow checking bucket region

  statement {
    sid    = "GetBucketLocation"
    effect = "Allow"

    actions = [
      "s3:GetBucketLocation"
    ]

    resources = [
      var.media_bucket_arn,
      var.backup_bucket_arn
    ]
  }


  # Allow listing media objects

  statement {
    sid    = "ListMediaBucket"
    effect = "Allow"

    actions = [
      "s3:ListBucket"
    ]

    resources = [
      var.media_bucket_arn
    ]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"

      values = [
        "uploads",
        "uploads/*"
      ]
    }
  }


  # Allow listing application and database backups

  statement {
    sid    = "ListBackupBucket"
    effect = "Allow"

    actions = [
      "s3:ListBucket"
    ]

    resources = [
      var.backup_bucket_arn
    ]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"

      values = [
        "code",
        "code/*",
        "database",
        "database/*"
      ]
    }
  }


  # Allow uploading WordPress files and backups

  statement {
    sid    = "UploadWordPressBackups"
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:AbortMultipartUpload"
    ]

    resources = [
      "${var.media_bucket_arn}/uploads/*",
      "${var.backup_bucket_arn}/code/*",
      "${var.backup_bucket_arn}/database/*"
    ]
  }
}


# ==================================================
# Disaster Recovery S3 permissions
# ==================================================

data "aws_iam_policy_document" "dr_s3" {

  # Allow checking bucket region

  statement {
    sid    = "GetBucketLocation"
    effect = "Allow"

    actions = [
      "s3:GetBucketLocation"
    ]

    resources = [
      var.media_bucket_arn,
      var.backup_bucket_arn
    ]
  }


  # Allow listing media objects

  statement {
    sid    = "ListMediaBucket"
    effect = "Allow"

    actions = [
      "s3:ListBucket"
    ]

    resources = [
      var.media_bucket_arn
    ]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"

      values = [
        "uploads",
        "uploads/*"
      ]
    }
  }


  # Allow listing application and database backups

  statement {
    sid    = "ListBackupBucket"
    effect = "Allow"

    actions = [
      "s3:ListBucket"
    ]

    resources = [
      var.backup_bucket_arn
    ]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"

      values = [
        "code",
        "code/*",
        "database",
        "database/*"
      ]
    }
  }


  # Allow downloading WordPress files and backups

  statement {
    sid    = "DownloadWordPressBackups"
    effect = "Allow"

    actions = [
      "s3:GetObject"
    ]

    resources = [
      "${var.media_bucket_arn}/uploads/*",
      "${var.backup_bucket_arn}/code/*",
      "${var.backup_bucket_arn}/database/*"
    ]
  }
}


# ==================================================
# Create custom IAM policies
# ==================================================

resource "aws_iam_policy" "s3" {
  for_each = {
    prod = data.aws_iam_policy_document.prod_s3.json
    dr   = data.aws_iam_policy_document.dr_s3.json
  }

  name = "${var.project_name}-${var.environment}-${each.key}-s3-policy"

  description = "Least privilege S3 access for WordPress ${each.key}"

  policy = each.value

  tags = {
    Name = "${var.project_name}-${var.environment}-${each.key}-s3-policy"
  }
}


# ==================================================
# Attach custom S3 policies to IAM roles
# ==================================================

resource "aws_iam_role_policy_attachment" "s3" {
  for_each = local.roles

  role       = aws_iam_role.main[each.key].name
  policy_arn = aws_iam_policy.s3[each.key].arn
}


# ==================================================
# Attach AWS Systems Manager managed policy
# ==================================================

resource "aws_iam_role_policy_attachment" "ssm" {
  for_each = local.roles

  role = aws_iam_role.main[each.key].name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}


# ==================================================
# Create EC2 IAM instance profiles
# ==================================================

resource "aws_iam_instance_profile" "main" {
  for_each = local.roles

  name = "${var.project_name}-${var.environment}-${each.key}-profile"

  role = aws_iam_role.main[each.key].name

  depends_on = [
    aws_iam_role_policy_attachment.s3,
    aws_iam_role_policy_attachment.ssm
  ]

  tags = {
    Name = "${var.project_name}-${var.environment}-${each.key}-profile"
    Role = each.value
  }
}
