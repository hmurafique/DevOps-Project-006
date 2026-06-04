# VPC
resource "aws_vpc" "two-tier-vpc" {
  cidr_block = var.vpc-cidr
  tags = {
    Name = var.vpc-name
  }
}

# Internet Gateway
resource "aws_internet_gateway" "two-tier-igw" {
  vpc_id = aws_vpc.two-tier-vpc.id
  tags = {
    Name = var.igw-name
  }
}

# Public Subnets
resource "aws_subnet" "two-tier-pub-sub1" {
  vpc_id                  = aws_vpc.two-tier-vpc.id
  cidr_block              = var.public-cidr1
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = var.public-subnet1
  }
}

resource "aws_subnet" "two-tier-pub-sub2" {
  vpc_id                  = aws_vpc.two-tier-vpc.id
  cidr_block              = var.public-cidr2
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true
  tags = {
    Name = var.public-subnet2
  }
}

# Private Subnets
resource "aws_subnet" "two-tier-pvt-sub1" {
  vpc_id            = aws_vpc.two-tier-vpc.id
  cidr_block        = var.private-cidr1
  availability_zone = "us-east-1a"
  tags = {
    Name = var.private-subnet1
  }
}

resource "aws_subnet" "two-tier-pvt-sub2" {
  vpc_id            = aws_vpc.two-tier-vpc.id
  cidr_block        = var.private-cidr2
  availability_zone = "us-east-1b"
  tags = {
    Name = var.private-subnet2
  }
}

# Elastic IPs for NAT
resource "aws_eip" "two-tier-eip1" {
  domain = "vpc"
  tags = {
    Name = var.eip-name1
  }
}

resource "aws_eip" "two-tier-eip2" {
  domain = "vpc"
  tags = {
    Name = var.eip-name2
  }
}

# NAT Gateways
resource "aws_nat_gateway" "two-tier-ngw1" {
  allocation_id = aws_eip.two-tier-eip1.id
  subnet_id     = aws_subnet.two-tier-pub-sub1.id
  tags = {
    Name = var.ngw-name1
  }
}

resource "aws_nat_gateway" "two-tier-ngw2" {
  allocation_id = aws_eip.two-tier-eip2.id
  subnet_id     = aws_subnet.two-tier-pub-sub2.id
  tags = {
    Name = var.ngw-name2
  }
}

# Public Route Tables
resource "aws_route_table" "two-tier-pub-rt1" {
  vpc_id = aws_vpc.two-tier-vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.two-tier-igw.id
  }
  tags = {
    Name = var.public-rt-name1
  }
}

resource "aws_route_table" "two-tier-pub-rt2" {
  vpc_id = aws_vpc.two-tier-vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.two-tier-igw.id
  }
  tags = {
    Name = var.public-rt-name2
  }
}

# Private Route Tables
resource "aws_route_table" "two-tier-pvt-rt1" {
  vpc_id = aws_vpc.two-tier-vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.two-tier-ngw1.id
  }
  tags = {
    Name = var.private-rt-name1
  }
}

resource "aws_route_table" "two-tier-pvt-rt2" {
  vpc_id = aws_vpc.two-tier-vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.two-tier-ngw2.id
  }
  tags = {
    Name = var.private-rt-name2
  }
}

# Route Table Associations
resource "aws_route_table_association" "pub-sub1-association" {
  subnet_id      = aws_subnet.two-tier-pub-sub1.id
  route_table_id = aws_route_table.two-tier-pub-rt1.id
}

resource "aws_route_table_association" "pub-sub2-association" {
  subnet_id      = aws_subnet.two-tier-pub-sub2.id
  route_table_id = aws_route_table.two-tier-pub-rt2.id
}

resource "aws_route_table_association" "pvt-sub1-association" {
  subnet_id      = aws_subnet.two-tier-pvt-sub1.id
  route_table_id = aws_route_table.two-tier-pvt-rt1.id
}

resource "aws_route_table_association" "pvt-sub2-association" {
  subnet_id      = aws_subnet.two-tier-pvt-sub2.id
  route_table_id = aws_route_table.two-tier-pvt-rt2.id
}
