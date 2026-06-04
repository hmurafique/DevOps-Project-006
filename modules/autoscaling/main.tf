# Data sources
data "aws_ami" "amazon-linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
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

data "aws_security_group" "two-tier-web-sg" {
  filter {
    name   = "tag:Name"
    values = [var.web-sg-name]
  }
}

data "aws_lb_target_group" "two-tier-tg" {
  name = var.tg-name
}

data "aws_iam_instance_profile" "two-tier-instance-profile" {
  name = var.instance-profile-name
}

# Launch Template
resource "aws_launch_template" "two-tier-lt" {
  name          = var.launch-template-name
  image_id      = data.aws_ami.amazon-linux.id
  instance_type = "t2.micro"

  iam_instance_profile {
    name = data.aws_iam_instance_profile.two-tier-instance-profile.name
  }

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [data.aws_security_group.two-tier-web-sg.id]
  }

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>Two-Tier AWS Infrastructure - Deployed with Terraform</h1>" > /var/www/html/index.html
  EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = var.ami_name
    }
  }

  tags = {
    Name = var.launch-template-name
  }
}

# Auto Scaling Group
resource "aws_autoscaling_group" "two-tier-asg" {
  name                = var.asg-name
  desired_capacity    = 2
  min_size            = 1
  max_size            = 4
  target_group_arns   = [data.aws_lb_target_group.two-tier-tg.arn]
  vpc_zone_identifier = [
    data.aws_subnet.two-tier-pub-sub1.id,
    data.aws_subnet.two-tier-pub-sub2.id
  ]

  launch_template {
    id      = aws_launch_template.two-tier-lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = var.asg-name
    propagate_at_launch = true
  }
}
