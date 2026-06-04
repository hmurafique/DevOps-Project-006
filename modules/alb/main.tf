# Data sources
data "aws_vpc" "two-tier-vpc" {
  filter {
    name   = "tag:Name"
    values = [var.vpc-name]
  }
}

data "aws_subnet" "two-tier-pub-sub1" {
  filter {
    name   = "tag:Name"
    values = [var.public-subnet-name1]
  }
}

data "aws_subnet" "two-tier-pub-sub2" {
  filter {
    name   = "tag:Name"
    values = [var.public-subnet-name2]
  }
}

data "aws_security_group" "two-tier-alb-sg" {
  filter {
    name   = "tag:Name"
    values = [var.web-alb-sg-name]
  }
}

# Target Group
resource "aws_lb_target_group" "two-tier-tg" {
  name     = var.tg-name
  port     = 80
  protocol = "HTTP"
  vpc_id   = data.aws_vpc.two-tier-vpc.id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = "/"
    matcher             = "200"
  }

  tags = {
    Name = var.tg-name
  }
}

# Application Load Balancer
resource "aws_lb" "two-tier-alb" {
  name               = var.alb-name
  internal           = false
  load_balancer_type = "application"
  security_groups    = [data.aws_security_group.two-tier-alb-sg.id]
  subnets            = [
    data.aws_subnet.two-tier-pub-sub1.id,
    data.aws_subnet.two-tier-pub-sub2.id
  ]

  tags = {
    Name = var.alb-name
  }
}

# ALB Listener
resource "aws_lb_listener" "two-tier-alb-listener" {
  load_balancer_arn = aws_lb.two-tier-alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.two-tier-tg.arn
  }
}
