# Example: how a team uses the vpc module.
# Same pattern as terraform/secure-buckets/ — calls the module with simple values.

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "lab_vpc" {
  source = "../modules/vpc"

  vpc_name             = "danar-lab-vpc"
  vpc_cidr             = "10.0.0.0/16"
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
  availability_zones   = ["us-east-2a", "us-east-2b"]

  # Keep false in the lab — NAT costs ~$32/month
  enable_nat_gateway = false

  tags = {
    Project = "aws-cloud-security-labs"
    Env     = "lab"
  }
}

output "vpc_id" {
  value = module.lab_vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.lab_vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.lab_vpc.private_subnet_ids
}
