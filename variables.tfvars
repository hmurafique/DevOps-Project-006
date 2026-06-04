# VPC
VPC-NAME         = "Two-Tier-VPC"
VPC-CIDR         = "10.0.0.0/16"
IGW-NAME         = "Two-Tier-Internet-Gateway"
PUBLIC-CIDR1     = "10.0.1.0/24"
PUBLIC-SUBNET1   = "Two-Tier-Public-Subnet1"
PUBLIC-CIDR2     = "10.0.2.0/24"
PUBLIC-SUBNET2   = "Two-Tier-Public-Subnet2"
PRIVATE-CIDR1    = "10.0.3.0/24"
PRIVATE-SUBNET1  = "Two-Tier-Private-Subnet1"
PRIVATE-CIDR2    = "10.0.4.0/24"
PRIVATE-SUBNET2  = "Two-Tier-Private-Subnet2"
EIP-NAME1        = "Two-Tier-Elastic-IP1"
EIP-NAME2        = "Two-Tier-Elastic-IP2"
NGW-NAME1        = "Two-Tier-NAT1"
NGW-NAME2        = "Two-Tier-NAT2"
PUBLIC-RT-NAME1  = "Two-Tier-Public-Route-Table1"
PUBLIC-RT-NAME2  = "Two-Tier-Public-Route-Table2"
PRIVATE-RT-NAME1 = "Two-Tier-Private-Route-Table1"
PRIVATE-RT-NAME2 = "Two-Tier-Private-Route-Table2"

# Security Group
ALB-SG-NAME = "Two-Tier-alb-sg"
WEB-SG-NAME = "Two-Tier-web-sg"
DB-SG-NAME  = "Two-Tier-db-sg"

# RDS
SG-NAME      = "two-tier-rds-subnet-group"
RDS-USERNAME = "admin"
RDS-PWD      = "Admin1234!"
DB-NAME      = "twotierdb"
RDS-NAME     = "two-tier-rds"

# ALB
TG-NAME  = "Two-Tier-TG"
ALB-NAME = "Two-Tier-ALB"

# IAM
IAM-ROLE              = "two-tier-iam-role"
IAM-POLICY            = "two-tier-iam-policy"
INSTANCE-PROFILE-NAME = "two-tier-instance-profile"

# Autoscaling
AMI-NAME             = "Two-Tier-Web-Server"
LAUNCH-TEMPLATE-NAME = "Two-Tier-Launch-Template"
ASG-NAME             = "Two-Tier-ASG"
