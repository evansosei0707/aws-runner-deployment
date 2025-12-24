# DNS Module - Route 53 Configuration
# Creates hosted zone for custom domains
# Note: App Runner custom domain associations handle DNS validation automatically

# Route 53 Hosted Zone
resource "aws_route53_zone" "main" {
  name = var.domain_name

  tags = merge(
    var.tags,
    {
      Name        = var.domain_name
      Description = "Hosted zone for fast-blog application"
    }
  )
}

# Note: DNS validation records are created automatically by App Runner
# when you associate a custom domain. You need to manually add the
# validation CNAME records shown in the App Runner console to this
# hosted zone, or use the AWS console to complete the validation.
