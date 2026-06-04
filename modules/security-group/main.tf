# Data source to get VPC ID
data "aws_vpc" "two-tier-vpc" {
  filter {
    name   = "tag:Name"
    values = [var.vpc-name]
  }
}

# ALB Security Group
resource "aws_security_group" "two-tier-alb-sg" {
  name        = var.alb-sg-name
  description = "Security group for Application Load Balancer"
  vpc_id      = data.aws_vpc.two-tier-vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTP"
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTPS"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = var.alb-sg-name
  }
}

# Web Server Security Group
resource "aws_security_group" "two-tier-web-sg" {
  name        = var.web-sg-name
  description = "Security group for Web Servers"
  vpc_id      = data.aws_vpc.two-tier-vpc.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.two-tier-alb-sg.id]
    description     = "Allow HTTP from ALB"
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow SSH"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = var.web-sg-name
  }
}

# Database Security Group
resource "aws_security_group" "two-tier-db-sg" {
  name        = var.db-sg-name
  description = "Security group for RDS Database"
  vpc_id      = data.aws_vpc.two-tier-vpc.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.two-tier-web-sg.id]
    description     = "Allow MySQL from Web Servers"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = var.db-sg-name
  }
}
