# Data sources
data "aws_subnet" "two-tier-pvt-sub1" {
  filter {
    name   = "tag:Name"
    values = [var.private-subnet-name1]
  }
}

data "aws_subnet" "two-tier-pvt-sub2" {
  filter {
    name   = "tag:Name"
    values = [var.private-subnet-name2]
  }
}

data "aws_security_group" "two-tier-db-sg" {
  filter {
    name   = "tag:Name"
    values = [var.db-sg-name]
  }
}

# RDS Subnet Group
resource "aws_db_subnet_group" "two-tier-rds-subnet-group" {
  name       = var.sg-name
  subnet_ids = [
    data.aws_subnet.two-tier-pvt-sub1.id,
    data.aws_subnet.two-tier-pvt-sub2.id
  ]

  tags = {
    Name = var.sg-name
  }
}

# RDS Instance
resource "aws_db_instance" "two-tier-rds" {
  identifier           = var.rds-name
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  allocated_storage    = 20
  storage_type         = "gp2"
  username             = var.rds-username
  password             = var.rds-pwd
  db_name              = var.db-name
  db_subnet_group_name = aws_db_subnet_group.two-tier-rds-subnet-group.name
  vpc_security_group_ids = [data.aws_security_group.two-tier-db-sg.id]
  skip_final_snapshot  = true
  multi_az             = false
  publicly_accessible  = false

  tags = {
    Name = var.rds-name
  }
}
