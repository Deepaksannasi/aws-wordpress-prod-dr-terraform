output "prod_instance_id" {
  description = "Production EC2 instance ID"
  value       = aws_instance.main["prod"].id
}

output "dr_instance_id" {
  description = "DR EC2 instance ID"
  value       = aws_instance.main["dr"].id
}

output "prod_private_ip" {
  description = "Production EC2 private IP"
  value       = aws_instance.main["prod"].private_ip
}

output "dr_private_ip" {
  description = "DR EC2 private IP"
  value       = aws_instance.main["dr"].private_ip
}

output "prod_public_ip" {
  description = "Production EC2 public IP"
  value       = aws_instance.main["prod"].public_ip
}

output "dr_public_ip" {
  description = "DR EC2 public IP"
  value       = aws_instance.main["dr"].public_ip
}

output "ami_id" {
  description = "Amazon Linux 2023 AMI ID"
  value       = nonsensitive(data.aws_ssm_parameter.al2023.value)
}

output "compressed_user_data_sizes" {
  description = "Compressed user data size in bytes"

  value = {
    for role, payload in local.wordpress_user_data :

    role => length(payload) * 3 / 4 -
    (
      endswith(payload, "==") ? 2 :
      endswith(payload, "=") ? 1 : 0
    )
  }
}
