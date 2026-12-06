# Request ACM public certificate

resource "aws_acm_certificate" "main" {
  domain_name = var.domain_name

  subject_alternative_names = [
    "dr.${var.domain_name}"
  ]

  validation_method = "DNS"
  key_algorithm     = "RSA_2048"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${var.project_name}-certificate"
  }
}


# Create Route 53 DNS validation records

resource "aws_route53_record" "validation" {
  for_each = toset([
    var.domain_name,
    "dr.${var.domain_name}"
  ])

  zone_id = var.hosted_zone_id

  name = one([
    for dvo in aws_acm_certificate.main.domain_validation_options :
    dvo.resource_record_name
    if dvo.domain_name == each.key
  ])

  type = one([
    for dvo in aws_acm_certificate.main.domain_validation_options :
    dvo.resource_record_type
    if dvo.domain_name == each.key
  ])

  records = [
    one([
      for dvo in aws_acm_certificate.main.domain_validation_options :
      dvo.resource_record_value
      if dvo.domain_name == each.key
    ])
  ]

  ttl             = 60
  allow_overwrite = false
}


# Wait for ACM certificate validation

resource "aws_acm_certificate_validation" "main" {
  certificate_arn = aws_acm_certificate.main.arn

  validation_record_fqdns = [
    for record in aws_route53_record.validation :
    record.fqdn
  ]

  timeouts {
    create = "45m"
  }
}
