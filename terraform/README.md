# Fast-Blog AWS App Runner Deployment - Terraform Infrastructure

This directory contains Terraform Infrastructure as Code (IaC) to deploy the fast-blog application (FastAPI backend + Vue.js frontend) to AWS App Runner with supporting services.

## 📋 Table of Contents

- [Architecture Overview](#architecture-overview)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Quick Start](#quick-start)
- [Detailed Deployment Guide](#detailed-deployment-guide)
- [Configuration](#configuration)
- [Outputs](#outputs)
- [Troubleshooting](#troubleshooting)
- [Cost Estimates](#cost-estimates)
- [Cleanup](#cleanup)

## 🏗️ Architecture Overview

This Terraform project deploys the following AWS resources:

```
┌─────────────────────────────────────────────────────────────┐
│                         Route 53                            │
│  my-projects-aws.site → Frontend App Runner                 │
│  api.my-projects-aws.site → Backend App Runner              │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      App Runner Services                     │
│  ┌──────────────────┐         ┌──────────────────┐          │
│  │  Frontend        │         │  Backend         │          │
│  │  (Vue.js/Nginx)  │────────▶│  (FastAPI)       │          │
│  │  Port: 80        │  HTTPS  │  Port: 8000      │          │
│  │  Auto-scale: 1-3 │         │  Auto-scale: 1-3 │          │
│  └──────────────────┘         └──────────────────┘          │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                  Amazon ECR (Private)                        │
│  ┌──────────────────┐         ┌──────────────────┐          │
│  │ fast-blog-       │         │ fast-blog-       │          │
│  │ frontend         │         │ backend          │          │
│  └──────────────────┘         └──────────────────┘          │
└─────────────────────────────────────────────────────────────┘
```

### AWS Resources Created

- **2 ECR Repositories** - Private Docker image storage
- **2 IAM Roles** - ECR access and instance roles for App Runner
- **2 App Runner Services** - Fully managed container services
- **1 Route 53 Hosted Zone** - DNS management
- **DNS Records** - Custom domain validation and routing

## ✅ Prerequisites

Before you begin, ensure you have:

1. **AWS Account** with appropriate permissions
2. **AWS CLI** installed and configured
   ```bash
   aws configure
   ```
3. **Terraform** (>= 1.0) installed
   ```bash
   terraform --version
   ```
4. **Docker** installed for building images
   ```bash
   docker --version
   ```
5. **Domain Name** - `my-projects-aws.site` registered in Namecheap
6. **Git** - To clone the repository

## 📁 Project Structure

```
terraform/
├── modules/
│   ├── ecr/                    # ECR repositories module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── iam/                    # IAM roles module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── app_runner/             # App Runner services module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── dns/                    # Route 53 DNS module
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── environments/
│   └── dev/
│       ├── main.tf             # Main configuration
│       ├── variables.tf        # Variable definitions
│       ├── outputs.tf          # Output definitions
│       └── terraform.tfvars.example  # Example configuration
└── README.md                   # This file
```

## 🚀 Quick Start

```bash
# 1. Navigate to dev environment
cd terraform/environments/dev

# 2. Copy example tfvars
cp terraform.tfvars.example terraform.tfvars

# 3. Initialize Terraform
terraform init

# 4. Create ECR repositories first
terraform apply -target=module.ecr

# 5. Build and push Docker images (see Detailed Guide below)

# 6. Update terraform.tfvars with image URIs

# 7. Deploy full infrastructure
terraform apply

# 8. Update Namecheap nameservers with Route 53 nameservers from output
```

## 📖 Detailed Deployment Guide

### Phase 1: Infrastructure Setup

#### Step 1: Configure Terraform Variables

```bash
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and update:
- `domain_name` - Your domain (e.g., `my-projects-aws.site`)
- `backend_custom_domain` - Backend subdomain (e.g., `api.my-projects-aws.site`)
- `frontend_custom_domain` - Frontend domain (e.g., `my-projects-aws.site`)

**Note:** Leave `backend_image_uri` and `frontend_image_uri` as placeholders for now.

#### Step 2: Initialize Terraform

```bash
terraform init
```

This will:
- Download required providers (AWS)
- Initialize backend
- Prepare modules

#### Step 3: Create ECR Repositories

```bash
terraform apply -target=module.ecr
```

Review the plan and type `yes` to confirm. This creates:
- `fast-blog-backend` ECR repository
- `fast-blog-frontend` ECR repository

**Save the repository URLs from the output!**

### Phase 2: Build and Push Docker Images

#### Step 4: Authenticate Docker to ECR

```bash
# Get your AWS account ID
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
AWS_REGION="us-east-1"

# Login to ECR
aws ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin \
  $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com
```

#### Step 5: Build and Push Backend Image

```bash
# Navigate to backend directory
cd /root/AWS-Projects/aws-app-runner-deployment/fast-blog

# Build the image
docker build -t fast-blog-backend:latest .

# Tag the image
docker tag fast-blog-backend:latest \
  $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/fast-blog-backend:latest

# Push to ECR
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/fast-blog-backend:latest
```

#### Step 6: Build and Push Frontend Image

```bash
# Navigate to frontend directory
cd /root/AWS-Projects/aws-app-runner-deployment/fast-blog-frontend

# Build the image
docker build -t fast-blog-frontend:latest .

# Tag the image
docker tag fast-blog-frontend:latest \
  $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/fast-blog-frontend:latest

# Push to ECR
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/fast-blog-frontend:latest
```

#### Step 7: Update terraform.tfvars with Image URIs

```bash
cd /root/AWS-Projects/aws-app-runner-deployment/terraform/environments/dev
```

Edit `terraform.tfvars` and update:

```hcl
backend_image_uri  = "<account-id>.dkr.ecr.us-east-1.amazonaws.com/fast-blog-backend:latest"
frontend_image_uri = "<account-id>.dkr.ecr.us-east-1.amazonaws.com/fast-blog-frontend:latest"
```

### Phase 3: Deploy App Runner Services

#### Step 8: Deploy Full Infrastructure

```bash
terraform apply
```

Review the plan carefully. This will create:
- IAM roles
- App Runner services (backend and frontend)
- Route 53 hosted zone
- DNS validation records
- Custom domain associations

Type `yes` to confirm. **Deployment takes 5-10 minutes.**

#### Step 9: Get Route 53 Nameservers

After deployment completes, note the `route53_nameservers` output:

```bash
terraform output route53_nameservers
```

You'll see something like:
```
[
  "ns-123.awsdns-12.com",
  "ns-456.awsdns-45.net",
  "ns-789.awsdns-78.org",
  "ns-012.awsdns-01.co.uk"
]
```

### Phase 4: Configure DNS

#### Step 10: Update Namecheap Nameservers

1. Log in to [Namecheap](https://www.namecheap.com)
2. Go to **Domain List** → Select your domain
3. Click **Manage**
4. Under **Nameservers**, select **Custom DNS**
5. Enter the 4 Route 53 nameservers from Step 9
6. Click **Save**

**DNS propagation takes 15-30 minutes** (up to 48 hours in rare cases).

### Phase 5: Verification

#### Step 11: Test App Runner Default URLs

```bash
# Get service URLs
terraform output backend_service_url
terraform output frontend_service_url

# Test backend
curl $(terraform output -raw backend_service_url)
# Expected: {"msg": "Hello FastAPI🚀"}

# Test frontend (open in browser)
echo $(terraform output -raw frontend_service_url)
```

#### Step 12: Test Custom Domains (after DNS propagation)

```bash
# Test backend custom domain
curl https://api.my-projects-aws.site/
# Expected: {"msg": "Hello FastAPI🚀"}

# Test frontend custom domain (open in browser)
# https://my-projects-aws.site
```

#### Step 13: Verify HTTPS Certificates

- Both custom domains should have valid HTTPS certificates
- No browser warnings
- Certificates are automatically issued by AWS

## ⚙️ Configuration

### Environment Variables

#### Backend (`backend_env_vars`)

```hcl
backend_env_vars = {
  SECRET_KEY   = "your-secure-random-key-here"  # Change in production!
  DATABASE_URL = "sqlite:///./sql_app.db"       # Or PostgreSQL connection string
}
```

#### Frontend (`frontend_env_vars`)

```hcl
frontend_env_vars = {
  VITE_API_BASE_URL = "https://api.my-projects-aws.site"
}
```

### Auto-Scaling

Adjust in `terraform.tfvars`:

```hcl
backend_min_instances    = 1
backend_max_instances    = 3
backend_max_concurrency  = 100

frontend_min_instances   = 1
frontend_max_instances   = 3
frontend_max_concurrency = 100
```

### Resource Sizing

Adjust CPU and memory in `terraform.tfvars`:

```hcl
backend_cpu    = "1024"  # 1 vCPU
backend_memory = "2048"  # 2 GB

frontend_cpu    = "1024"  # 1 vCPU
frontend_memory = "2048"  # 2 GB
```

## 📤 Outputs

After deployment, Terraform provides useful outputs:

```bash
# View all outputs
terraform output

# Specific outputs
terraform output ecr_backend_repository_url
terraform output backend_service_url
terraform output route53_nameservers
terraform output deployment_instructions
```

## 🔧 Troubleshooting

### Issue: "No such image" when pushing to ECR

**Solution:** Ensure you've built the image first:
```bash
docker build -t fast-blog-backend:latest .
```

### Issue: App Runner service fails to start

**Solution:** Check App Runner logs:
```bash
aws apprunner list-services
aws logs tail /aws/apprunner/fast-blog-backend/service --follow
```

Common causes:
- Incorrect image URI
- Missing environment variables
- Port mismatch (backend should expose 8000, frontend 80)

### Issue: Custom domain not working

**Solution:**
1. Verify nameservers are updated in Namecheap
2. Check DNS propagation: `dig my-projects-aws.site NS`
3. Wait 15-30 minutes for propagation
4. Check custom domain status:
   ```bash
   terraform output backend_custom_domain_status
   terraform output frontend_custom_domain_status
   ```

### Issue: Terraform state locked

**Solution:**
```bash
# Force unlock (use with caution)
terraform force-unlock <lock-id>
```

### Issue: Frontend can't connect to backend

**Solution:**
1. Verify `VITE_API_BASE_URL` is set correctly in `frontend_env_vars`
2. Check CORS configuration in backend
3. Ensure backend is accessible: `curl https://api.my-projects-aws.site/`

## 💰 Cost Estimates

Approximate monthly costs (us-east-1):

| Service | Configuration | Estimated Cost |
|---------|--------------|----------------|
| App Runner (Backend) | 1 vCPU, 2GB, 1-3 instances | $15-45/month |
| App Runner (Frontend) | 1 vCPU, 2GB, 1-3 instances | $15-45/month |
| ECR Storage | ~500MB images | $0.05/month |
| Route 53 Hosted Zone | 1 zone | $0.50/month |
| Route 53 Queries | Standard queries | $0.40/month |
| **Total** | | **~$31-91/month** |

**Note:** Costs vary based on:
- Number of running instances
- Request volume
- Data transfer
- Image storage

## 🧹 Cleanup

To destroy all resources and avoid charges:

```bash
cd terraform/environments/dev

# Destroy all resources
terraform destroy

# Confirm by typing 'yes'
```

**Warning:** This will permanently delete:
- App Runner services
- ECR repositories and images
- Route 53 hosted zone
- IAM roles

**Manual cleanup required:**
- Revert Namecheap nameservers to default

## 📚 Additional Resources

- [AWS App Runner Documentation](https://docs.aws.amazon.com/apprunner/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Vue.js Documentation](https://vuejs.org/)

## 🤝 Support

For issues or questions:
1. Check the [Troubleshooting](#troubleshooting) section
2. Review AWS App Runner logs
3. Verify Terraform configuration

## 📝 License

This infrastructure code is provided as-is for educational and deployment purposes.
