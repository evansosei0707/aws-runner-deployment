# IAM Module Outputs

output "ecr_access_role_arn" {
  description = "ARN of the IAM role for App Runner ECR access"
  value       = aws_iam_role.apprunner_ecr_access.arn
}

output "instance_role_arn" {
  description = "ARN of the IAM instance role for App Runner services"
  value       = aws_iam_role.apprunner_instance_role.arn
}

output "ecr_access_role_name" {
  description = "Name of the IAM role for App Runner ECR access"
  value       = aws_iam_role.apprunner_ecr_access.name
}

output "instance_role_name" {
  description = "Name of the IAM instance role for App Runner services"
  value       = aws_iam_role.apprunner_instance_role.name
}
