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
