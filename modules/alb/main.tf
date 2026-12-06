# ==================================================
# Application Load Balancers
# ==================================================

resource "aws_lb" "main" {
  for_each = var.instances

  name = "${var.project_name}-${var.environment}-${each.key}-alb"

  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"

  security_groups = [
    var.alb_security_group_id
  ]

  subnets = var.public_subnet_ids

  enable_deletion_protection = var.enable_deletion_protection

  enable_http2               = true
  drop_invalid_header_fields = true

  idle_timeout = 60

  tags = {
    Name        = "${var.project_name}-${var.environment}-${each.key}-alb"
    Role        = each.key
    Application = "WordPress"
    Tier        = "LoadBalancer"
  }
}


# ==================================================
# Target Groups
# ==================================================

resource "aws_lb_target_group" "main" {
  for_each = var.instances

  name = "${var.project_name}-${var.environment}-${each.key}-tg"

  port        = 80
  protocol    = "HTTP"
  target_type = "instance"

  vpc_id = var.vpc_id

  deregistration_delay = 30

  health_check {
    enabled = true

    path     = var.health_check_path
    protocol = "HTTP"
    port     = "traffic-port"

    interval = 30
    timeout  = 5

    healthy_threshold   = 2
    unhealthy_threshold = 2

    matcher = "200"
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-${each.key}-tg"
    Role        = each.key
    Application = "WordPress"
  }
}


# ==================================================
# Register EC2 Instances with Target Groups
# ==================================================

resource "aws_lb_target_group_attachment" "main" {
  for_each = var.instances

  target_group_arn = aws_lb_target_group.main[each.key].arn

  target_id = each.value.instance_id

  port = 80
}


# ==================================================
# HTTP Listener - Redirect to HTTPS
# ==================================================

resource "aws_lb_listener" "http" {
  for_each = var.instances

  load_balancer_arn = aws_lb.main[each.key].arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-${each.key}-http"
    Role = each.key
  }
}


# ==================================================
# HTTPS Listener - Forward to Target Group
# ==================================================

resource "aws_lb_listener" "https" {
  for_each = var.instances

  load_balancer_arn = aws_lb.main[each.key].arn

  port     = 443
  protocol = "HTTPS"

  ssl_policy      = var.ssl_policy
  certificate_arn = var.certificate_arn

  default_action {
    type = "forward"

    target_group_arn = aws_lb_target_group.main[each.key].arn
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-${each.key}-https"
    Role = each.key
  }
}


