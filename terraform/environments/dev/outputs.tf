# Outputs for Dev Environment

# ECR Outputs
output "ecr_backend_repository_url" {
  description = "URL of the backend ECR repository"
  value       = module.ecr.backend_repository_url
}

output "ecr_frontend_repository_url" {
  description = "URL of the frontend ECR repository"
  value       = module.ecr.frontend_repository_url
}

# App Runner Service URLs
output "backend_service_url" {
  description = "Default URL of the backend App Runner service"
  value       = "https://${module.app_runner.backend_service_url}"
}

output "frontend_service_url" {
  description = "Default URL of the frontend App Runner service"
  value       = "https://${module.app_runner.frontend_service_url}"
}

# Custom Domain URLs
output "backend_custom_domain_url" {
  description = "Custom domain URL for backend service"
  value       = var.backend_custom_domain != "" ? "https://${var.backend_custom_domain}" : "Not configured"
}

output "frontend_custom_domain_url" {
  description = "Custom domain URL for frontend service"
  value       = var.frontend_custom_domain != "" ? "https://${var.frontend_custom_domain}" : "Not configured"
}

# Route 53 Nameservers
output "route53_nameservers" {
  description = "Route 53 nameservers to configure in Namecheap"
  value       = module.dns.hosted_zone_name_servers
}

# Service Status
output "backend_service_status" {
  description = "Status of the backend App Runner service"
  value       = module.app_runner.backend_service_status
}

output "frontend_service_status" {
  description = "Status of the frontend App Runner service"
  value       = module.app_runner.frontend_service_status
}

# Custom Domain Status
output "backend_custom_domain_status" {
  description = "Status of backend custom domain association"
  value       = module.app_runner.backend_custom_domain_status
}

output "frontend_custom_domain_status" {
  description = "Status of frontend custom domain association"
  value       = module.app_runner.frontend_custom_domain_status
}

# Deployment Instructions
output "deployment_instructions" {
  description = "Next steps for deployment"
  value       = <<-EOT
    
    ========================================
    DEPLOYMENT NEXT STEPS
    ========================================
    
    1. Build and push Docker images to ECR:
       
       Backend:
       aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${module.ecr.backend_repository_url}
       cd ../../fast-blog
       docker build -t ${module.ecr.backend_repository_url}:latest .
       docker push ${module.ecr.backend_repository_url}:latest
       
       Frontend:
       cd ../fast-blog-frontend
       docker build -t ${module.ecr.frontend_repository_url}:latest .
       docker push ${module.ecr.frontend_repository_url}:latest
    
    2. Update terraform.tfvars with image URIs:
       backend_image_uri  = "${module.ecr.backend_repository_url}:latest"
       frontend_image_uri = "${module.ecr.frontend_repository_url}:latest"
    
    3. Apply Terraform again to deploy services:
       terraform apply
    
    4. Update Namecheap nameservers with Route 53 nameservers (shown above)
    
    5. Wait for DNS propagation (15-30 minutes)
    
    6. Access your application:
       Backend:  ${var.backend_custom_domain != "" ? "https://${var.backend_custom_domain}" : "Use default App Runner URL"}
       Frontend: ${var.frontend_custom_domain != "" ? "https://${var.frontend_custom_domain}" : "Use default App Runner URL"}
    
    ========================================
  EOT
}
