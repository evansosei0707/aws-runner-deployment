# Variables for Dev Environment

# AWS Configuration
variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

# Domain Configuration
variable "domain_name" {
  description = "Primary domain name (e.g., my-projects-aws.site)"
  type        = string
}

variable "backend_custom_domain" {
  description = "Custom domain for backend service (e.g., api.my-projects-aws.site)"
  type        = string
}

variable "frontend_custom_domain" {
  description = "Custom domain for frontend service (e.g., my-projects-aws.site)"
  type        = string
}

# ECR Configuration
variable "backend_repository_name" {
  description = "Name of the ECR repository for backend"
  type        = string
  default     = "fast-blog-backend"
}

variable "frontend_repository_name" {
  description = "Name of the ECR repository for frontend"
  type        = string
  default     = "fast-blog-frontend"
}

# IAM Configuration
variable "ecr_access_role_name" {
  description = "Name of the IAM role for App Runner ECR access"
  type        = string
  default     = "fast-blog-apprunner-ecr-access"
}

variable "instance_role_name" {
  description = "Name of the IAM instance role for App Runner services"
  type        = string
  default     = "fast-blog-apprunner-instance"
}

# App Runner Service Names
variable "backend_service_name" {
  description = "Name of the backend App Runner service"
  type        = string
  default     = "fast-blog-backend"
}

variable "frontend_service_name" {
  description = "Name of the frontend App Runner service"
  type        = string
  default     = "fast-blog-frontend"
}

# Docker Image URIs
variable "backend_image_uri" {
  description = "Full URI of the backend Docker image in ECR"
  type        = string
}

variable "frontend_image_uri" {
  description = "Full URI of the frontend Docker image in ECR"
  type        = string
}

# Backend Service Configuration
variable "backend_port" {
  description = "Port the backend service listens on"
  type        = string
  default     = "8000"
}

variable "backend_cpu" {
  description = "CPU units for backend service"
  type        = string
  default     = "1024"
}

variable "backend_memory" {
  description = "Memory for backend service"
  type        = string
  default     = "2048"
}

variable "backend_env_vars" {
  description = "Environment variables for backend service"
  type        = map(string)
  default = {
    SECRET_KEY   = "change-this-to-a-secure-random-key-in-production"
    DATABASE_URL = "sqlite:///./sql_app.db"
  }
}

# Frontend Service Configuration
variable "frontend_port" {
  description = "Port the frontend service listens on"
  type        = string
  default     = "80"
}

variable "frontend_cpu" {
  description = "CPU units for frontend service"
  type        = string
  default     = "1024"
}

variable "frontend_memory" {
  description = "Memory for frontend service"
  type        = string
  default     = "2048"
}

variable "frontend_env_vars" {
  description = "Environment variables for frontend service"
  type        = map(string)
  default     = {}
  # Will be set in terraform.tfvars with VITE_API_BASE_URL
}

# Auto-scaling Configuration
variable "backend_min_instances" {
  description = "Minimum number of backend instances"
  type        = number
  default     = 1
}

variable "backend_max_instances" {
  description = "Maximum number of backend instances"
  type        = number
  default     = 3
}

variable "backend_max_concurrency" {
  description = "Maximum concurrent requests per backend instance"
  type        = number
  default     = 100
}

variable "frontend_min_instances" {
  description = "Minimum number of frontend instances"
  type        = number
  default     = 1
}

variable "frontend_max_instances" {
  description = "Maximum number of frontend instances"
  type        = number
  default     = 3
}

variable "frontend_max_concurrency" {
  description = "Maximum concurrent requests per frontend instance"
  type        = number
  default     = 100
}

# Auto Deployments
variable "auto_deployments_enabled" {
  description = "Enable automatic deployments when new images are pushed to ECR"
  type        = bool
  default     = false
}

# Common Tags
variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default = {
    Project     = "fast-blog"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
