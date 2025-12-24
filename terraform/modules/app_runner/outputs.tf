# App Runner Module Outputs

# Backend Service Outputs
output "backend_service_id" {
  description = "ID of the backend App Runner service"
  value       = aws_apprunner_service.backend.service_id
}

output "backend_service_arn" {
  description = "ARN of the backend App Runner service"
  value       = aws_apprunner_service.backend.arn
}

output "backend_service_url" {
  description = "Default URL of the backend App Runner service"
  value       = aws_apprunner_service.backend.service_url
}

output "backend_service_status" {
  description = "Status of the backend App Runner service"
  value       = aws_apprunner_service.backend.status
}

# Frontend Service Outputs
output "frontend_service_id" {
  description = "ID of the frontend App Runner service"
  value       = aws_apprunner_service.frontend.service_id
}

output "frontend_service_arn" {
  description = "ARN of the frontend App Runner service"
  value       = aws_apprunner_service.frontend.arn
}

output "frontend_service_url" {
  description = "Default URL of the frontend App Runner service"
  value       = aws_apprunner_service.frontend.service_url
}

output "frontend_service_status" {
  description = "Status of the frontend App Runner service"
  value       = aws_apprunner_service.frontend.status
}

# Custom Domain Validation Records
output "backend_domain_validation_records" {
  description = "DNS validation records for backend custom domain"
  value = var.backend_custom_domain != "" ? [
    for record in aws_apprunner_custom_domain_association.backend[0].certificate_validation_records : {
      name   = record.name
      type   = record.type
      value  = record.value
      status = record.status
    }
  ] : []
}

output "frontend_domain_validation_records" {
  description = "DNS validation records for frontend custom domain"
  value = var.frontend_custom_domain != "" ? [
    for record in aws_apprunner_custom_domain_association.frontend[0].certificate_validation_records : {
      name   = record.name
      type   = record.type
      value  = record.value
      status = record.status
    }
  ] : []
}

# Custom Domain Status
output "backend_custom_domain_status" {
  description = "Status of backend custom domain association"
  value       = var.backend_custom_domain != "" ? aws_apprunner_custom_domain_association.backend[0].status : "not_configured"
}

output "frontend_custom_domain_status" {
  description = "Status of frontend custom domain association"
  value       = var.frontend_custom_domain != "" ? aws_apprunner_custom_domain_association.frontend[0].status : "not_configured"
}
