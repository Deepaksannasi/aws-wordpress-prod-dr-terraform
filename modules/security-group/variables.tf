variable "project_name" {
  description = "Project name used for security group naming"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where security groups will be created"
  type        = string
}

variable "alb_ingress_cidr" {
  description = "Trusted IPv4 CIDR allowed to access ALBs"
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.alb_ingress_cidr)) &&
      endswith(var.alb_ingress_cidr, "/32")
    )
    error_message = "Use a trusted IPv4 address with /32 during bootstrap."
  }
}
