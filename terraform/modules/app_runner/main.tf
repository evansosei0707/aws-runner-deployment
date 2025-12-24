# App Runner Module - Service Deployment
# Creates App Runner services for backend and frontend

# Backend App Runner Service (FastAPI)
resource "aws_apprunner_service" "backend" {
  service_name = var.backend_service_name

  source_configuration {
    authentication_configuration {
      access_role_arn = var.ecr_access_role_arn
    }

    image_repository {
      image_identifier      = var.backend_image_uri
      image_repository_type = "ECR"

      image_configuration {
        port = var.backend_port

        runtime_environment_variables = var.backend_env_vars
      }
    }

    auto_deployments_enabled = var.auto_deployments_enabled
  }

  instance_configuration {
    cpu               = var.backend_cpu
    memory            = var.backend_memory
    instance_role_arn = var.instance_role_arn
  }

  health_check_configuration {
    protocol            = "HTTP"
    path                = "/"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 1
    unhealthy_threshold = 5
  }

  auto_scaling_configuration_arn = aws_apprunner_auto_scaling_configuration_version.backend.arn

  tags = merge(
    var.tags,
    {
      Name        = var.backend_service_name
      Service     = "backend"
      Description = "FastAPI backend service"
    }
  )
}

# Frontend App Runner Service (Vue.js + Nginx)
resource "aws_apprunner_service" "frontend" {
  service_name = var.frontend_service_name

  source_configuration {
    authentication_configuration {
      access_role_arn = var.ecr_access_role_arn
    }

    image_repository {
      image_identifier      = var.frontend_image_uri
      image_repository_type = "ECR"

      image_configuration {
        port = var.frontend_port

        runtime_environment_variables = var.frontend_env_vars
      }
    }

    auto_deployments_enabled = var.auto_deployments_enabled
  }

  instance_configuration {
    cpu               = var.frontend_cpu
    memory            = var.frontend_memory
    instance_role_arn = var.instance_role_arn
  }

  health_check_configuration {
    protocol            = "HTTP"
    path                = "/"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 1
    unhealthy_threshold = 5
  }

  auto_scaling_configuration_arn = aws_apprunner_auto_scaling_configuration_version.frontend.arn

  tags = merge(
    var.tags,
    {
      Name        = var.frontend_service_name
      Service     = "frontend"
      Description = "Vue.js frontend service"
    }
  )
}

# Auto Scaling Configuration for Backend
resource "aws_apprunner_auto_scaling_configuration_version" "backend" {
  auto_scaling_configuration_name = "${var.backend_service_name}-autoscaling"

  max_concurrency = var.backend_max_concurrency
  max_size        = var.backend_max_instances
  min_size        = var.backend_min_instances

  tags = merge(
    var.tags,
    {
      Name    = "${var.backend_service_name}-autoscaling"
      Service = "backend"
    }
  )
}

# Auto Scaling Configuration for Frontend
resource "aws_apprunner_auto_scaling_configuration_version" "frontend" {
  auto_scaling_configuration_name = "${var.frontend_service_name}-autoscaling"

  max_concurrency = var.frontend_max_concurrency
  max_size        = var.frontend_max_instances
  min_size        = var.frontend_min_instances

  tags = merge(
    var.tags,
    {
      Name    = "${var.frontend_service_name}-autoscaling"
      Service = "frontend"
    }
  )
}

# Custom Domain Association for Backend
resource "aws_apprunner_custom_domain_association" "backend" {
  count = var.backend_custom_domain != "" ? 1 : 0

  domain_name = var.backend_custom_domain
  service_arn = aws_apprunner_service.backend.arn
}

# Custom Domain Association for Frontend
resource "aws_apprunner_custom_domain_association" "frontend" {
  count = var.frontend_custom_domain != "" ? 1 : 0

  domain_name = var.frontend_custom_domain
  service_arn = aws_apprunner_service.frontend.arn
}
