terraform {
  required_version = ">= 1.10.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.owner
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

module "network" {
  source = "../../modules/network"

  name_prefix              = local.name_prefix
  vpc_cidr                 = var.vpc_cidr
  azs                      = slice(data.aws_availability_zones.available.names, 0, 2)
  public_subnet_cidrs      = ["10.20.1.0/24", "10.20.2.0/24"]
  private_app_subnet_cidrs = ["10.20.11.0/24", "10.20.12.0/24"]
  private_db_subnet_cidrs  = ["10.20.21.0/24", "10.20.22.0/24"]
}

module "security" {
  source = "../../modules/security"

  name_prefix = local.name_prefix
  vpc_id      = module.network.vpc_id
}

module "load_balancer" {
  source = "../../modules/load-balancer"

  name_prefix       = local.name_prefix
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
}

module "compute" {
  source = "../../modules/compute"

  name_prefix            = local.name_prefix
  private_app_subnet_ids = module.network.private_app_subnet_ids
  app_sg_id              = module.security.app_sg_id
  instance_profile_name  = module.security.instance_profile_name
  target_group_arn       = module.load_balancer.target_group_arn
  instance_type          = var.instance_type
  min_size               = var.min_size
  max_size               = var.max_size
  db_host                = module.database.db_endpoint
  db_secret_arn          = module.database.db_secret_arn
  aws_region             = var.aws_region
}

module "database" {
  source = "../../modules/database"

  name_prefix           = local.name_prefix
  private_db_subnet_ids = module.network.private_db_subnet_ids
  db_sg_id              = module.security.db_sg_id
  db_instance_class     = var.db_instance_class
  app_role_name         = module.security.app_role_name
}

module "storage" {
  source = "../../modules/storage"

  name_prefix   = local.name_prefix
  app_role_name = module.security.app_role_name
}
