module "vpc" {
  source           = "./modules/vpc"
  vpc-name         = var.VPC-NAME
  vpc-cidr         = var.VPC-CIDR
  igw-name         = var.IGW-NAME
  public-cidr1     = var.PUBLIC-CIDR1
  public-subnet1   = var.PUBLIC-SUBNET1
  public-cidr2     = var.PUBLIC-CIDR2
  public-subnet2   = var.PUBLIC-SUBNET2
  private-cidr1    = var.PRIVATE-CIDR1
  private-subnet1  = var.PRIVATE-SUBNET1
  private-cidr2    = var.PRIVATE-CIDR2
  private-subnet2  = var.PRIVATE-SUBNET2
  eip-name1        = var.EIP-NAME1
  eip-name2        = var.EIP-NAME2
  ngw-name1        = var.NGW-NAME1
  ngw-name2        = var.NGW-NAME2
  public-rt-name1  = var.PUBLIC-RT-NAME1
  public-rt-name2  = var.PUBLIC-RT-NAME2
  private-rt-name1 = var.PRIVATE-RT-NAME1
  private-rt-name2 = var.PRIVATE-RT-NAME2
}

module "security-group" {
  source      = "./modules/security-group"
  vpc-name    = var.VPC-NAME
  alb-sg-name = var.ALB-SG-NAME
  web-sg-name = var.WEB-SG-NAME
  db-sg-name  = var.DB-SG-NAME
  depends_on  = [module.vpc]
}

module "iam" {
  source                = "./modules/iam"
  iam-role              = var.IAM-ROLE
  iam-policy            = var.IAM-POLICY
  instance-profile-name = var.INSTANCE-PROFILE-NAME
}

module "rds" {
  source               = "./modules/rds"
  sg-name              = var.SG-NAME
  private-subnet-name1 = var.PRIVATE-SUBNET1
  private-subnet-name2 = var.PRIVATE-SUBNET2
  db-sg-name           = var.DB-SG-NAME
  rds-username         = var.RDS-USERNAME
  rds-pwd              = var.RDS-PWD
  db-name              = var.DB-NAME
  rds-name             = var.RDS-NAME
  depends_on           = [module.security-group]
}

module "alb" {
  source              = "./modules/alb"
  public-subnet-name1 = var.PUBLIC-SUBNET1
  public-subnet-name2 = var.PUBLIC-SUBNET2
  web-alb-sg-name     = var.ALB-SG-NAME
  alb-name            = var.ALB-NAME
  tg-name             = var.TG-NAME
  vpc-name            = var.VPC-NAME
  depends_on          = [module.security-group]
}

module "autoscaling" {
  source                = "./modules/autoscaling"
  ami_name              = var.AMI-NAME
  launch-template-name  = var.LAUNCH-TEMPLATE-NAME
  instance-profile-name = var.INSTANCE-PROFILE-NAME
  web-sg-name           = var.WEB-SG-NAME
  tg-name               = var.TG-NAME
  public-subnet-name1   = var.PUBLIC-SUBNET1
  public-subnet-name2   = var.PUBLIC-SUBNET2
  asg-name              = var.ASG-NAME
  depends_on            = [module.alb, module.iam]
}
