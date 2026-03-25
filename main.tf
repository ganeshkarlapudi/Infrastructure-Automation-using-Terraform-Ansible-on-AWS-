# -------------------------------------------------------
# Root Module — Wiring Everything Together
# Production-Ready Multi-Tier AWS Infrastructure
# -------------------------------------------------------

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# --- AWS Provider ---
provider "aws" {
  region = var.aws_region
}

# -------------------------------------------------------
# Module 1: VPC (Networking Layer)
# -------------------------------------------------------
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
  project_name         = var.project_name
}

# -------------------------------------------------------
# Module 2: Security Groups (Security Layer)
# Depends on VPC for vpc_id and subnet IDs
# -------------------------------------------------------
module "security_groups" {
  source = "./modules/security_groups"

  vpc_id             = module.vpc.vpc_id
  vpc_cidr           = var.vpc_cidr
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids
  allowed_ssh_cidr   = var.allowed_ssh_cidr
  project_name       = var.project_name
}

# -------------------------------------------------------
# Module 3: ALB (Application Load Balancer)
# Depends on VPC for public subnets and SG module for ALB SG
# -------------------------------------------------------
module "alb" {
  source = "./modules/alb"

  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  alb_sg_id         = module.security_groups.alb_sg_id
  project_name      = var.project_name
}

# -------------------------------------------------------
# Module 4: Autoscaling (Compute Layer)
# Depends on VPC, SG, and ALB modules
# -------------------------------------------------------
module "autoscaling" {
  source = "./modules/autoscaling"

  ami_id             = var.ami_id
  instance_type      = var.instance_type
  key_name           = var.key_name
  app_sg_id          = module.security_groups.app_sg_id
  private_subnet_ids = module.vpc.private_subnet_ids
  target_group_arn   = module.alb.target_group_arn
  project_name       = var.project_name
}
