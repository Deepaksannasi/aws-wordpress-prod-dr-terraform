# ==========================================
# 1. ALB Security Group
# ==========================================

resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Security group for application load balancers"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-alb-sg"
    Tier = "LoadBalancer"
  }
}


# ==========================================
# 2. Production EC2 Security Group
# ==========================================

resource "aws_security_group" "prod_ec2" {
  name        = "${var.project_name}-prod-ec2-sg"
  description = "Security group for production WordPress EC2"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-prod-ec2-sg"
    Tier = "Application"
    Role = "Production"
  }
}


# ==========================================
# 3. DR EC2 Security Group
# ==========================================

resource "aws_security_group" "dr_ec2" {
  name        = "${var.project_name}-dr-ec2-sg"
  description = "Security group for DR WordPress EC2"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-dr-ec2-sg"
    Tier = "Application"
    Role = "DR"
  }
}


# ==========================================
# 4. Production RDS Security Group
# ==========================================

resource "aws_security_group" "prod_rds" {
  name        = "${var.project_name}-prod-rds-sg"
  description = "Security group for production MySQL RDS"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-prod-rds-sg"
    Tier = "Database"
    Role = "Production"
  }
}


# ==========================================
# 5. DR RDS Security Group
# ==========================================

resource "aws_security_group" "dr_rds" {
  name        = "${var.project_name}-dr-rds-sg"
  description = "Security group for DR MySQL RDS"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.project_name}-dr-rds-sg"
    Tier = "Database"
    Role = "DR"
  }
}


# ==========================================
# 6. ALB Inbound Rules
# ==========================================

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id

  description = "HTTP from trusted administrator"

  cidr_ipv4   = var.alb_ingress_cidr
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id

  description = "HTTPS from trusted administrator"

  cidr_ipv4   = var.alb_ingress_cidr
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}

# ==========================================
# 7. EC2 Inbound Rules
# ==========================================

resource "aws_vpc_security_group_ingress_rule" "prod_ec2_http" {
  security_group_id = aws_security_group.prod_ec2.id

  description                  = "Allow HTTP from ALB"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "dr_ec2_http" {
  security_group_id = aws_security_group.dr_ec2.id

  description                  = "Allow HTTP from ALB"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}


# ==========================================
# 8. RDS Inbound Rules
# ==========================================

resource "aws_vpc_security_group_ingress_rule" "prod_rds_mysql" {
  security_group_id = aws_security_group.prod_rds.id

  description                  = "Allow MySQL from production EC2"
  referenced_security_group_id = aws_security_group.prod_ec2.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "dr_rds_mysql" {
  security_group_id = aws_security_group.dr_rds.id

  description                  = "Allow MySQL from DR EC2"
  referenced_security_group_id = aws_security_group.dr_ec2.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
}


# ==========================================
# 9. ALB Outbound Rules
# ==========================================

resource "aws_vpc_security_group_egress_rule" "alb_to_prod_ec2" {
  security_group_id = aws_security_group.alb.id

  description                  = "Allow HTTP to production EC2"
  referenced_security_group_id = aws_security_group.prod_ec2.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_dr_ec2" {
  security_group_id = aws_security_group.alb.id

  description                  = "Allow HTTP to DR EC2"
  referenced_security_group_id = aws_security_group.dr_ec2.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}


# ==========================================
# 10. EC2 Outbound Rules
# ==========================================

resource "aws_vpc_security_group_egress_rule" "prod_ec2_outbound" {
  security_group_id = aws_security_group.prod_ec2.id

  description = "Allow outbound traffic from production EC2"
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

resource "aws_vpc_security_group_egress_rule" "dr_ec2_outbound" {
  security_group_id = aws_security_group.dr_ec2.id

  description = "Allow outbound traffic from DR EC2"
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}
