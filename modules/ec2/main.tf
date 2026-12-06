# ==================================================
# Retrieve latest Amazon Linux 2023 AMI
# ==================================================

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}


# ==================================================
# Create Production and DR EC2 instances
# ==================================================

resource "aws_instance" "main" {
  for_each = var.instances

  ami           = data.aws_ssm_parameter.al2023.value
  instance_type = var.instance_type

  # Network configuration

  subnet_id = each.value.subnet_id

  vpc_security_group_ids = [
    each.value.security_group_id
  ]

  associate_public_ip_address = true

  # IAM instance profile

  iam_instance_profile = each.value.instance_profile_name

  # WordPress automated installation

  user_data_base64 = local.wordpress_user_data[each.key]

  user_data_replace_on_change = true

  # EC2 metadata security

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "disabled"
  }

  # Root EBS volume

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true

    tags = {
      Name = "${var.project_name}-${var.environment}-${each.key}-root"
    }
  }

  # CPU credit configuration

  credit_specification {
    cpu_credits = "standard"
  }

  # Basic CloudWatch monitoring

  monitoring = false

  tags = {
    Name        = "${var.project_name}-${var.environment}-${each.key}-ec2"
    Role        = each.key
    Application = "WordPress"
    Tier        = "Application"
  }

  lifecycle {
    precondition {
      condition = (
        length(local.wordpress_user_data[each.key]) * 3 / 4 -
        (
          endswith(local.wordpress_user_data[each.key], "==") ? 2 :
          endswith(local.wordpress_user_data[each.key], "=") ? 1 : 0
        )
      ) <= 16384

      error_message = "Compressed EC2 user data exceeds the AWS 16 KiB limit."
    }
  }
}

locals {
  wordpress_user_data = {
    for role, instance in var.instances :

    role => base64gzip(
      templatefile(
        var.wordpress_template_path,
        {
          aws_region    = var.aws_region
          server_role   = role
          db_address    = instance.db_address
          db_port       = instance.db_port
          db_name       = instance.db_name
          db_secret_arn = instance.db_secret_arn
          domain_name   = instance.domain_name

          media_bucket_name  = var.media_bucket_name
          backup_bucket_name = var.backup_bucket_name

          enable_file_sync = var.enable_file_sync
          enable_db_sync   = var.enable_db_sync

          common_script_b64 = filebase64(
            "${var.sync_scripts_path}/file-sync-common.sh"
          )

          prod_script_b64 = filebase64(
            "${var.sync_scripts_path}/prod-file-sync.sh"
          )

          dr_script_b64 = filebase64(
            "${var.sync_scripts_path}/dr-file-sync.sh"
          )

          cron_script_b64 = filebase64(
            "${var.sync_scripts_path}/setup-cron.sh"
          )

          db_common_script_b64 = filebase64(
            "${var.sync_scripts_path}/db-sync-common.sh"
          )

          db_backup_script_b64 = filebase64(
            "${var.sync_scripts_path}/db-backup.sh"
          )

          db_restore_script_b64 = filebase64(
            "${var.sync_scripts_path}/db-restore.sh"
          )
        }
      )
    )
  }
}
