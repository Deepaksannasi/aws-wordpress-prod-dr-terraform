resource "aws_route53_zone" "main" {
  name          = var.domain_name
  comment       = "WordPress Production and DR hosted zone"
  force_destroy = false

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name = "${var.project_name}-hosted-zone"
  }
}
