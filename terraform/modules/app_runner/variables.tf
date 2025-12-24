# App Runner Module Variables

# Service Names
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

# IAM Roles
variable "ecr_access_role_arn" {
  description = "ARN of the IAM role for ECR access"
  type        = string
}

variable "instance_role_arn" {
  description = "ARN of the IAM instance role"
  type        = string
}

# Image URIs
variable "backend_image_uri" {
  description = "Full URI of the backend Docker image in ECR (e.g., account.dkr.ecr.region.amazonaws.com/repo:tag)"
  type        = string
}

variable "frontend_image_uri" {
  description = "Full URI of the frontend Docker image in ECR (e.g., account.dkr.ecr.region.amazonaws.com/repo:tag)"
  type        = string
}

# Backend Configuration
variable "backend_port" {
  description = "Port the backend service listens on"
  type        = string
  default     = "8000"
}

variable "backend_cpu" {
  description = "CPU units for backend service (256, 512, 1024, 2048, 4096)"
  type        = string
  default     = "1024"
}

variable "backend_memory" {
  description = "Memory for backend service (512, 1024, 2048, 3072, 4096, 6144, 8192, 10240, 12288)"
  type        = string
  default     = "2048"
}

variable "backend_env_vars" {
  description = "Environment variables for backend service"
  type        = map(string)
  default     = {}
}

# Frontend Configuration
variable "frontend_port" {
  description = "Port the frontend service listens on"
  type        = string
  default     = "80"
}

variable "frontend_cpu" {
  description = "CPU units for frontend service (256, 512, 1024, 2048, 4096)"
  type        = string
  default     = "1024"
}

variable "frontend_memory" {
  description = "Memory for frontend service (512, 1024, 2048, 3072, 4096, 6144, 8192, 10240, 12288)"
  type        = string
  default     = "2048"
}

variable "frontend_env_vars" {
  description = "Environment variables for frontend service"
  type        = map(string)
  default     = {}
}

# Auto Scaling Configuration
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

# Custom Domains
variable "backend_custom_domain" {
  description = "Custom domain for backend service (e.g., api.example.com)"
  type        = string
  default     = ""
}

variable "frontend_custom_domain" {
  description = "Custom domain for frontend service (e.g., example.com)"
  type        = string
  default     = ""
}

# Auto Deployments
variable "auto_deployments_enabled" {
  description = "Enable automatic deployments when new images are pushed to ECR"
  type        = bool
  default     = false
}

# Tags
variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
