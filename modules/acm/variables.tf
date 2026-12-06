variable "domain_name" {
  description = "Primary domain name"
  type        = string
}

variable "hosted_zone_id" {
  description = "Route 53 public hosted zone ID"
  type        = string
}

variable "project_name" {
  description = "Project name for resource tagging"
  type        = string
}
