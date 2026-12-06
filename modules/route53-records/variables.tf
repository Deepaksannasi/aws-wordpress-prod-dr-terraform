variable "hosted_zone_id" {
  description = "Existing Route 53 public hosted zone ID"
  type        = string
}

variable "domain_name" {
  description = "Registered root domain name"
  type        = string
}

variable "evaluate_target_health" {
  description = "Evaluate health of the alias destination"
  type        = bool
  default     = true
}

variable "alb_targets" {
  description = "Production and DR ALB alias destinations"

  type = map(object({
    dns_name = string
    zone_id  = string
  }))
}
