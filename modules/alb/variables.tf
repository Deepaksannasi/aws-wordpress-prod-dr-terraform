variable "project_name" {
  description = "Project name for ALB resources"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the target groups"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets for the load balancers"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security group ID for both ALBs"
  type        = string
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS listeners"
  type        = string
}

variable "health_check_path" {
  description = "HTTP health check endpoint"
  type        = string
  default     = "/healthy.html"
}

variable "ssl_policy" {
  description = "TLS security policy for HTTPS listeners"
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}

variable "enable_deletion_protection" {
  description = "Enable ALB deletion protection"
  type        = bool
  default     = false
}

variable "instances" {
  description = "Production and DR target instances"

  type = map(object({
    instance_id = string
  }))
}


