# ==================================================
# Production ALB Outputs
# ==================================================

output "prod_alb_arn" {
  description = "Production ALB ARN"
  value       = aws_lb.main["prod"].arn
}

output "prod_alb_dns_name" {
  description = "Production ALB DNS name"
  value       = aws_lb.main["prod"].dns_name
}

output "prod_alb_zone_id" {
  description = "Production ALB canonical hosted zone ID"
  value       = aws_lb.main["prod"].zone_id
}

output "prod_target_group_arn" {
  description = "Production target group ARN"
  value       = aws_lb_target_group.main["prod"].arn
}

output "prod_http_listener_arn" {
  description = "Production HTTP listener ARN"
  value       = aws_lb_listener.http["prod"].arn
}

output "prod_https_listener_arn" {
  description = "Production HTTPS listener ARN"
  value       = aws_lb_listener.https["prod"].arn
}


# ==================================================
# DR ALB Outputs
# ==================================================

output "dr_alb_arn" {
  description = "DR ALB ARN"
  value       = aws_lb.main["dr"].arn
}

output "dr_alb_dns_name" {
  description = "DR ALB DNS name"
  value       = aws_lb.main["dr"].dns_name
}

output "dr_alb_zone_id" {
  description = "DR ALB canonical hosted zone ID"
  value       = aws_lb.main["dr"].zone_id
}

output "dr_target_group_arn" {
  description = "DR target group ARN"
  value       = aws_lb_target_group.main["dr"].arn
}

output "dr_http_listener_arn" {
  description = "DR HTTP listener ARN"
  value       = aws_lb_listener.http["dr"].arn
}

output "dr_https_listener_arn" {
  description = "DR HTTPS listener ARN"
  value       = aws_lb_listener.https["dr"].arn
}
