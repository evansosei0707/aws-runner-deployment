# IAM Module Variables

variable "ecr_access_role_name" {
  description = "Name of the IAM role for App Runner ECR access"
  type        = string
  default     = "apprunner-ecr-access-role"
}

variable "instance_role_name" {
  description = "Name of the IAM instance role for App Runner services"
  type        = string
  default     = "apprunner-instance-role"
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
