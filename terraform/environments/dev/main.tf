# Main Terraform Configuration for Dev Environment
# Orchestrates all modules to deploy the fast-blog application

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Optional: Configure backend for remote state storage
  # backend "s3" {
  #   bucket = "your-terraform-state-bucket"
  #   key    = "fast-blog/dev/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = "fast-blog"
      ManagedBy   = "Terraform"
    }
  }
}

# ECR Module - Create Docker image repositories
module "ecr" {
  source = "../../modules/ecr"

  backend_repository_name  = var.backend_repository_name
  frontend_repository_name = var.frontend_repository_name

  tags = var.common_tags
}

# IAM Module - Create roles for App Runner
module "iam" {
  source = "../../modules/iam"

  ecr_access_role_name = var.ecr_access_role_name
  instance_role_name   = var.instance_role_name

  tags = var.common_tags
}

# App Runner Module - Deploy backend and frontend services
module "app_runner" {
  source = "../../modules/app_runner"

  # Service names
  backend_service_name  = var.backend_service_name
  frontend_service_name = var.frontend_service_name

  # IAM roles
  ecr_access_role_arn = module.iam.ecr_access_role_arn
  instance_role_arn   = module.iam.instance_role_arn

  # Docker images
  backend_image_uri  = var.backend_image_uri
  frontend_image_uri = var.frontend_image_uri

  # Backend configuration
  backend_port     = var.backend_port
  backend_cpu      = var.backend_cpu
  backend_memory   = var.backend_memory
  backend_env_vars = var.backend_env_vars

  # Frontend configuration
  frontend_port     = var.frontend_port
  frontend_cpu      = var.frontend_cpu
  frontend_memory   = var.frontend_memory
  frontend_env_vars = var.frontend_env_vars

  # Auto-scaling
  backend_min_instances    = var.backend_min_instances
  backend_max_instances    = var.backend_max_instances
  backend_max_concurrency  = var.backend_max_concurrency
  frontend_min_instances   = var.frontend_min_instances
  frontend_max_instances   = var.frontend_max_instances
  frontend_max_concurrency = var.frontend_max_concurrency

  # Custom domains
  backend_custom_domain  = var.backend_custom_domain
  frontend_custom_domain = var.frontend_custom_domain

  # Auto deployments
  auto_deployments_enabled = var.auto_deployments_enabled

  tags = var.common_tags

  depends_on = [module.iam]
}

# DNS Module - Configure Route 53
module "dns" {
  source = "../../modules/dns"

  domain_name = var.domain_name
  tags        = var.common_tags
}
