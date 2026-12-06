output "hosted_zone_id" {
  description = "Route 53 hosted zone ID"
  value       = aws_route53_zone.main.zone_id
}

output "name_servers" {
  description = "Route 53 authoritative nameservers"
  value       = aws_route53_zone.main.name_servers
}

output "domain_name" {
  description = "Registered domain name"
  value       = aws_route53_zone.main.name
}
