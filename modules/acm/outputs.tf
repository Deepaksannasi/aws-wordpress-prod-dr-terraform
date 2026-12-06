output "certificate_arn" {
  description = "Validated ACM certificate ARN"
  value       = aws_acm_certificate_validation.main.certificate_arn
}

output "certificate_domain_name" {
  description = "Primary certificate domain"
  value       = aws_acm_certificate.main.domain_name
}

output "certificate_sans" {
  description = "Additional certificate domain names"
  value       = aws_acm_certificate.main.subject_alternative_names
}

output "validation_record_fqdns" {
  description = "ACM DNS validation records"
  value = [
    for record in aws_route53_record.validation :
    record.fqdn
  ]
}
