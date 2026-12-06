# ==================================================
# Production DNS Outputs
# ==================================================

output "prod_record_fqdn" {
  description = "Production DNS fully qualified domain name"
  value       = aws_route53_record.main["prod"].fqdn
}

output "prod_record_name" {
  description = "Production DNS record name"
  value       = aws_route53_record.main["prod"].name
}

output "prod_website_url" {
  description = "Production WordPress HTTPS URL"
  value       = "https://${trimsuffix(aws_route53_record.main["prod"].fqdn, ".")}"
}


# ==================================================
# DR DNS Outputs
# ==================================================

output "dr_record_fqdn" {
  description = "DR DNS fully qualified domain name"
  value       = aws_route53_record.main["dr"].fqdn
}

output "dr_record_name" {
  description = "DR DNS record name"
  value       = aws_route53_record.main["dr"].name
}

output "dr_website_url" {
  description = "DR WordPress HTTPS URL"
  value       = "https://${trimsuffix(aws_route53_record.main["dr"].fqdn, ".")}"
}
