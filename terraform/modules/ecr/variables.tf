# ECR Module Variables

variable "backend_repository_name" {
  description = "Name of the ECR repository for backend service"
  type        = string
  default     = "fast-blog-backend"
}

variable "frontend_repository_name" {
  description = "Name of the ECR repository for frontend service"
  type        = string
  default     = "fast-blog-frontend"
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
