# Production database outputs

output "prod_db_identifier" {
  description = "Production RDS identifier"
  value       = aws_db_instance.main["prod"].identifier
}

output "prod_db_address" {
  description = "Production RDS hostname"
  value       = aws_db_instance.main["prod"].address
}

output "prod_db_endpoint" {
  description = "Production RDS endpoint with port"
  value       = aws_db_instance.main["prod"].endpoint
}

output "prod_db_name" {
  description = "Production database name"
  value       = aws_db_instance.main["prod"].db_name
}

output "prod_db_secret_arn" {
  description = "Production database master secret ARN"
  value       = aws_db_instance.main["prod"].master_user_secret[0].secret_arn
}


# Disaster Recovery database outputs

output "dr_db_identifier" {
  description = "DR RDS identifier"
  value       = aws_db_instance.main["dr"].identifier
}

output "dr_db_address" {
  description = "DR RDS hostname"
  value       = aws_db_instance.main["dr"].address
}

output "dr_db_endpoint" {
  description = "DR RDS endpoint with port"
  value       = aws_db_instance.main["dr"].endpoint
}

output "dr_db_name" {
  description = "DR database name"
  value       = aws_db_instance.main["dr"].db_name
}

output "dr_db_secret_arn" {
  description = "DR database master secret ARN"
  value       = aws_db_instance.main["dr"].master_user_secret[0].secret_arn
}


# Common outputs

output "db_port" {
  description = "MySQL database port"
  value       = aws_db_instance.main["prod"].port
}

output "db_subnet_group_name" {
  description = "RDS subnet group name"
  value       = aws_db_subnet_group.main.name
}
