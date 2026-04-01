##############################################################
# TerraGoat Root — wires all modules together
# WARNING: intentionally vulnerable, do NOT deploy
##############################################################

terraform {
  required_version = ">= 1.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# VULN: hardcoded credentials in provider
provider "aws" {
  region     = "us-east-1"
  access_key = "AKIAIOSFODNN7EXAMPLE"
  secret_key = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
}

module "networking" {
  source      = "./modules/networking"
  name_prefix = "terragoat-root"
}

module "iam_admin" {
  source    = "./modules/iam"
  role_name = "terragoat-root-admin"
}

module "web_bucket" {
  source      = "./modules/s3"
  bucket_name = "terragoat-root-web"
}

module "web_instance" {
  source    = "./modules/ec2"
  subnet_id = module.networking.public_subnet_id
  sg_id     = module.networking.vpc_id  # intentionally wrong to show pass-through
}

module "database" {
  source      = "./modules/rds"
  db_name     = "rootdb"
  subnet_ids  = [module.networking.public_subnet_id]
  sg_id       = module.networking.vpc_id
  db_password = "root-password-123"
}

output "web_bucket_arn" {
  value = module.web_bucket.bucket_arn
}

output "admin_role_arn" {
  value = module.iam_admin.role_arn
}
