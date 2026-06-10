# DevOps Project 006 
# Two-Tier AWS Infrastructure with Terraform

![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?style=for-the-badge&logo=terraform)
![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?style=for-the-badge&logo=amazonaws)

> Deploy a complete Two-Tier AWS Infrastructure from scratch using Terraform modules — VPC, Security Groups, IAM, RDS, ALB, and Auto Scaling Group.

---

## Architecture Overview

```
Internet
    ↓
Application Load Balancer (ALB)
    ↓
Auto Scaling Group (EC2 Web Servers)
Public Subnet 1 (us-east-1a) | Public Subnet 2 (us-east-1b)
    ↓
RDS MySQL Database
Private Subnet 1 (us-east-1a) | Private Subnet 2 (us-east-1b)
```

---

## Infrastructure Components

| Component | AWS Service | Details |
|---|---|---|
| Network | VPC | CIDR: 10.0.0.0/16 |
| Public Subnets | 2x Subnets | us-east-1a, us-east-1b |
| Private Subnets | 2x Subnets | us-east-1a, us-east-1b |
| Internet Gateway | IGW | Public internet access |
| NAT Gateways | 2x NAT | Private subnet outbound |
| Elastic IPs | 2x EIP | For NAT Gateways |
| Route Tables | 4x RT | Public + Private |
| Security Groups | 3x SG | ALB, Web, DB |
| IAM | Role + Policy + Profile | SSM access for EC2 |
| Database | RDS MySQL 8.0 | db.t3.micro, private subnets |
| Load Balancer | ALB | Public facing, port 80 |
| Target Group | TG | Health check on / |
| Launch Template | EC2 t2.micro | Amazon Linux 2023 |
| Auto Scaling | ASG | Min:1, Desired:2, Max:4 |
| TF State | S3 + DynamoDB | Remote backend with lock |

---

## Tools and Technologies

![Terraform](https://img.shields.io/badge/Terraform-v1.15.4-7B42BC?style=flat&logo=terraform)
![AWS VPC](https://img.shields.io/badge/AWS-VPC-FF9900?style=flat&logo=amazonaws)
![AWS EC2](https://img.shields.io/badge/AWS-EC2-FF9900?style=flat&logo=amazonaws)
![AWS RDS](https://img.shields.io/badge/AWS-RDS-527FFF?style=flat&logo=amazonaws)
![AWS ALB](https://img.shields.io/badge/AWS-ALB-FF9900?style=flat&logo=amazonaws)
![AWS IAM](https://img.shields.io/badge/AWS-IAM-DD344C?style=flat&logo=amazonaws)
![AWS S3](https://img.shields.io/badge/AWS-S3-569A31?style=flat&logo=amazonaws)
![AWS DynamoDB](https://img.shields.io/badge/AWS-DynamoDB-4053D6?style=flat&logo=amazonaws)

---

## Project Structure

```
two-tier-aws/
├── backend.tf                        # S3 remote backend + provider
├── main.tf                           # Root module — calls all modules
├── variables.tf                      # Root variable declarations
├── variables.tfvars                  # Variable values
└── modules/
    ├── vpc/
    │   ├── main.tf                   # VPC, Subnets, IGW, NAT, Route Tables
    │   └── variables.tf
    ├── security-group/
    │   ├── main.tf                   # ALB SG, Web SG, DB SG
    │   └── variables.tf
    ├── iam/
    │   ├── main.tf                   # IAM Role, Policy, Instance Profile
    │   └── variables.tf
    ├── rds/
    │   ├── main.tf                   # RDS MySQL + Subnet Group
    │   └── variables.tf
    ├── alb/
    │   ├── main.tf                   # ALB, Target Group, Listener
    │   └── variables.tf
    └── autoscaling/
        ├── main.tf                   # Launch Template + ASG
        └── variables.tf
```

---

## Prerequisites

- AWS Account with IAM user (Access Key + Secret Key configured)
- Terraform installed (v1.0.0+)
- AWS CLI installed and configured

---

## Step-by-Step Implementation

### Step 1 — Create Project Directory Structure

```bash
cd /home/ubuntu
mkdir -p two-tier-aws/modules/vpc
mkdir -p two-tier-aws/modules/security-group
mkdir -p two-tier-aws/modules/iam
mkdir -p two-tier-aws/modules/rds
mkdir -p two-tier-aws/modules/alb
mkdir -p two-tier-aws/modules/autoscaling
cd two-tier-aws
```

---

### Step 2 — Create S3 Bucket and DynamoDB Table (Terraform State)

```bash
# S3 bucket
aws s3api create-bucket \
  --bucket two-tier-tfstate-umar \
  --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket two-tier-tfstate-umar \
  --versioning-configuration Status=Enabled

# DynamoDB table for state locking
aws dynamodb create-table \
  --table-name Two-Tier-Lock-Files \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

---

### Step 3 — backend.tf

```hcl
terraform {
  backend "s3" {
    bucket         = "two-tier-tfstate-umar"
    region         = "us-east-1"
    key            = "two-tier-aws/terraform.tfstate"
    dynamodb_table = "Two-Tier-Lock-Files"
    encrypt        = true
  }
  required_version = ">= 1.0.0"
  required_providers {
    aws = {
      version = ">= 5.0.0"
      source  = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}
```

---

### Step 4 — VPC Module (modules/vpc/main.tf)

Creates VPC, 2 Public Subnets, 2 Private Subnets, Internet Gateway, 2 NAT Gateways, 2 Elastic IPs, and Route Tables with associations.

```hcl
resource "aws_vpc" "two-tier-vpc" {
  cidr_block = var.vpc-cidr
  tags       = { Name = var.vpc-name }
}

resource "aws_internet_gateway" "two-tier-igw" {
  vpc_id = aws_vpc.two-tier-vpc.id
  tags   = { Name = var.igw-name }
}

resource "aws_subnet" "two-tier-pub-sub1" {
  vpc_id                  = aws_vpc.two-tier-vpc.id
  cidr_block              = var.public-cidr1
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  tags = { Name = var.public-subnet1 }
}
# pub-sub2, pvt-sub1, pvt-sub2, EIPs, NATs, Route Tables, Associations...
```

---

### Step 5 — Security Group Module (modules/security-group/main.tf)

Creates 3 security groups with least privilege access:

- **ALB SG** — allows HTTP (80) and HTTPS (443) from internet
- **Web SG** — allows HTTP (80) from ALB SG only, SSH (22) from anywhere
- **DB SG** — allows MySQL (3306) from Web SG only

---

### Step 6 — IAM Module (modules/iam/main.tf)

Creates IAM Role with EC2 trust policy, SSM access policy, and Instance Profile.

```hcl
resource "aws_iam_role" "two-tier-iam-role" {
  name = var.iam-role
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}
```

---

### Step 7 — RDS Module (modules/rds/main.tf)

Creates RDS Subnet Group and MySQL 8.0 instance in private subnets.

```hcl
resource "aws_db_instance" "two-tier-rds" {
  identifier          = var.rds-name
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  username            = var.rds-username
  password            = var.rds-pwd
  db_name             = var.db-name
  skip_final_snapshot = true
  publicly_accessible = false
}
```

---

### Step 8 — ALB Module (modules/alb/main.tf)

Creates Application Load Balancer, Target Group with health check on `/`, and HTTP Listener on port 80.

---

### Step 9 — Autoscaling Module (modules/autoscaling/main.tf)

Creates Launch Template with Amazon Linux 2023 and Apache user data, and Auto Scaling Group.

```bash
#!/bin/bash
yum update -y
yum install -y httpd
systemctl start httpd
systemctl enable httpd
echo "<h1>Two-Tier AWS Infrastructure - Deployed with Terraform</h1>" > /var/www/html/index.html
```

---

### Step 10 — Deploy

```bash
cd /home/ubuntu/two-tier-aws

terraform init
terraform plan -var-file=variables.tfvars
terraform apply -var-file=variables.tfvars --auto-approve
```

Expected output:
```
Apply complete! Resources: 32 added, 0 changed, 0 destroyed.
```

---

### Step 11 — Access the Application

```bash
aws elbv2 describe-load-balancers \
  --names Two-Tier-ALB \
  --query 'LoadBalancers[0].DNSName' \
  --output text
```

Open in browser: `http://<ALB-DNS-Name>`

---

## Final Result

| Resource | Status |
|---|---|
| VPC (10.0.0.0/16) | ✅ |
| 2 Public Subnets | ✅ |
| 2 Private Subnets | ✅ |
| Internet Gateway | ✅ |
| 2 NAT Gateways | ✅ |
| 4 Route Tables | ✅ |
| 3 Security Groups | ✅ |
| IAM Role + Policy + Profile | ✅ |
| RDS MySQL (private subnets) | ✅ |
| Application Load Balancer | ✅ |
| Target Group | ✅ |
| Launch Template | ✅ |
| Auto Scaling Group (2 EC2s) | ✅ |
| App accessible via ALB DNS | ✅ |

---

## Cleanup

```bash
cd /home/ubuntu/two-tier-aws
terraform destroy -var-file=variables.tfvars --auto-approve

# Delete S3 bucket and DynamoDB table
aws s3 rm s3://two-tier-tfstate-umar --recursive
aws s3api delete-bucket --bucket two-tier-tfstate-umar
aws dynamodb delete-table --table-name Two-Tier-Lock-Files
```

---

## Common Issues and Fixes

**NAT Gateway takes too long:** NAT Gateways take 2-3 minutes to provision — Terraform waits automatically.

**RDS creation timeout:** RDS takes 5-10 minutes — do not interrupt the apply.

**Target group unhealthy:** Wait 2-3 minutes after apply for EC2 instances to boot and Apache to start.

**DynamoDB deprecation warning:** `dynamodb_table` shows a deprecation warning in newer Terraform versions — this is just a warning, not an error.

---

## What I Learned

- Building modular Terraform infrastructure from scratch
- Managing remote Terraform state with S3 and DynamoDB locking
- Creating a secure two-tier architecture with public and private subnets
- Configuring Security Groups with least privilege access
- Setting up IAM roles and instance profiles for EC2
- Deploying RDS MySQL in private subnets for security
- Configuring ALB with health checks and target groups
- Using Auto Scaling Groups with Launch Templates
- Using Terraform data sources to reference resources across modules
