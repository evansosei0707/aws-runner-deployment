# IAM Module - Roles and Policies for App Runner
# Creates IAM roles for App Runner to access ECR and other AWS services

# IAM Role for App Runner to access ECR (pull images)
resource "aws_iam_role" "apprunner_ecr_access" {
  name = var.ecr_access_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "build.apprunner.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      Name        = var.ecr_access_role_name
      Description = "Allows App Runner to pull images from ECR"
    }
  )
}

# Attach AWS managed policy for ECR access
resource "aws_iam_role_policy_attachment" "apprunner_ecr_access" {
  role       = aws_iam_role.apprunner_ecr_access.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSAppRunnerServicePolicyForECRAccess"
}

# IAM Role for App Runner instance (for accessing other AWS services)
# This is optional but useful for future extensions (e.g., accessing S3, RDS, etc.)
resource "aws_iam_role" "apprunner_instance_role" {
  name = var.instance_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "tasks.apprunner.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      Name        = var.instance_role_name
      Description = "Instance role for App Runner services to access AWS resources"
    }
  )
}

# Example policy for instance role (CloudWatch Logs)
# App Runner automatically creates log groups, but this ensures proper permissions
resource "aws_iam_role_policy" "apprunner_instance_cloudwatch" {
  name = "cloudwatch-logs-policy"
  role = aws_iam_role.apprunner_instance_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "arn:aws:logs:*:*:log-group:/aws/apprunner/*"
      }
    ]
  })
}
