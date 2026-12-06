# ==================================================
# Production and DR Domain Names
# ==================================================

locals {
  record_names = {
    prod = var.domain_name
    dr   = "dr.${var.domain_name}"
  }
}


# ==================================================
# Route 53 A Alias Records
# ==================================================

resource "aws_route53_record" "main" {
  for_each = var.alb_targets

  zone_id = var.hosted_zone_id

  name = local.record_names[each.key]

  type = "A"

  allow_overwrite = false

  alias {
    name    = each.value.dns_name
    zone_id = each.value.zone_id

    evaluate_target_health = var.evaluate_target_health
  }
}
