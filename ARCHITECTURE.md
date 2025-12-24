# Fast-Blog AWS App Runner - Architecture Documentation

## 📐 Architecture Overview

This document provides a comprehensive technical overview of the fast-blog application architecture deployed on AWS App Runner using Infrastructure as Code (Terraform).

## 🎯 Design Principles

### 1. Cloud-Native
- Leverage AWS managed services
- Serverless container orchestration
- Automatic scaling and load balancing
- Managed infrastructure

### 2. Microservices
- Independent service deployment
- Service isolation
- API-based communication
- Separate scaling policies

### 3. Infrastructure as Code
- Reproducible deployments
- Version-controlled infrastructure
- Modular and reusable components
- Environment consistency

### 4. Security First
- Least-privilege access
- Encrypted data at rest and in transit
- Private container registries
- No hardcoded credentials

### 5. Cost Optimization
- Pay-per-use pricing model
- Auto-scaling based on demand
- Resource right-sizing
- Lifecycle management

## 🏗️ System Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Internet Users                          │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             │ HTTPS (443)
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Namecheap DNS                              │
│                  (Domain Registrar)                             │
│                                                                 │
│  Nameservers delegated to Route 53                             │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Amazon Route 53                              │
│                  (DNS Management)                               │
│                                                                 │
│  ┌──────────────────────┐      ┌──────────────────────┐        │
│  │ my-projects-aws.site │      │ api.my-projects-aws  │        │
│  │        (A/CNAME)     │      │    .site (A/CNAME)   │        │
│  └──────────┬───────────┘      └──────────┬───────────┘        │
└─────────────┼──────────────────────────────┼──────────────────┘
              │                              │
              │                              │
              ▼                              ▼
┌─────────────────────────┐    ┌─────────────────────────┐
│   AWS Certificate       │    │   AWS Certificate       │
│   Manager (ACM)         │    │   Manager (ACM)         │
│   - Auto SSL/TLS        │    │   - Auto SSL/TLS        │
│   - Auto renewal        │    │   - Auto renewal        │
└─────────────────────────┘    └─────────────────────────┘
              │                              │
              │                              │
              ▼                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      AWS App Runner                             │
│                                                                 │
│  ┌──────────────────────────────┐  ┌──────────────────────────┐│
│  │  Frontend Service            │  │  Backend Service         ││
│  │  ┌────────────────────────┐  │  │  ┌────────────────────┐ ││
│  │  │ Instance 1             │  │  │  │ Instance 1         │ ││
│  │  │ - Vue.js + Nginx       │  │  │  │ - FastAPI          │ ││
│  │  │ - Port 80              │  │  │  │ - Port 8000        │ ││
│  │  │ - 1 vCPU, 2GB RAM      │  │  │  │ - 1 vCPU, 2GB RAM  │ ││
│  │  └────────────────────────┘  │  │  └────────────────────┘ ││
│  │  ┌────────────────────────┐  │  │  ┌────────────────────┐ ││
│  │  │ Instance 2 (optional)  │  │  │  │ Instance 2 (opt.)  │ ││
│  │  └────────────────────────┘  │  │  └────────────────────┘ ││
│  │  ┌────────────────────────┐  │  │  ┌────────────────────┐ ││
│  │  │ Instance 3 (optional)  │  │  │  │ Instance 3 (opt.)  │ ││
│  │  └────────────────────────┘  │  │  └────────────────────┘ ││
│  │                              │  │                        ││
│  │  Auto-scaling: 1-3 instances │  │  Auto-scaling: 1-3     ││
│  │  Max concurrency: 100        │  │  Max concurrency: 100  ││
│  └──────────────┬───────────────┘  └──────────┬─────────────┘│
└─────────────────┼──────────────────────────────┼──────────────┘
                  │                              │
                  │ Pull images                  │ Pull images
                  ▼                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                  Amazon ECR (Private)                           │
│                                                                 │
│  ┌──────────────────────────┐  ┌──────────────────────────┐    │
│  │ fast-blog-frontend       │  │ fast-blog-backend        │    │
│  │ - Image scanning         │  │ - Image scanning         │    │
│  │ - Lifecycle policies     │  │ - Lifecycle policies     │    │
│  │ - Encryption (AES256)    │  │ - Encryption (AES256)    │    │
│  └──────────────────────────┘  └──────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
                  ▲                              ▲
                  │                              │
                  │ Push images                  │ Push images
                  │                              │
┌─────────────────┴──────────────────────────────┴─────────────────┐
│                    Developer Workstation                          │
│                    - Docker                                       │
│                    - AWS CLI                                      │
│                    - Terraform                                    │
└───────────────────────────────────────────────────────────────────┘
```

### Component Interaction Flow

```
User Request Flow:
1. User → Browser → https://my-projects-aws.site
2. DNS Resolution → Namecheap → Route 53
3. Route 53 → Returns App Runner endpoint
4. Browser → App Runner Frontend (HTTPS)
5. Frontend → Loads Vue.js application
6. Frontend → API call to https://api.my-projects-aws.site
7. DNS Resolution → Route 53 → App Runner Backend
8. Backend → Processes request (FastAPI)
9. Backend → Returns JSON response
10. Frontend → Renders data
```

## 🔧 Component Details

### 1. Frontend Service (Vue.js + Nginx)

**Technology Stack:**
- Vue.js 3 (JavaScript framework)
- Vite (Build tool)
- Nginx Alpine (Web server)

**Container Specifications:**
```dockerfile
# Build stage
FROM node:18-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build

# Serve stage
FROM nginx:alpine
COPY --from=builder /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

**App Runner Configuration:**
- CPU: 1 vCPU (1024 units)
- Memory: 2 GB (2048 MB)
- Port: 80
- Health check: HTTP GET /
- Auto-scaling: 1-3 instances
- Max concurrency: 100 requests/instance

**Environment Variables:**
- `VITE_API_BASE_URL`: Backend API endpoint

**Responsibilities:**
- Serve static assets (HTML, CSS, JS)
- Client-side routing
- API communication
- User interface rendering

### 2. Backend Service (FastAPI)

**Technology Stack:**
- Python 3.11
- FastAPI (Web framework)
- Uvicorn (ASGI server)
- SQLite (Database)

**Container Specifications:**
```dockerfile
FROM python:3.11-slim
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc libpq-dev postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Install Python dependencies
COPY backend/requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY backend/ .

# Create non-root user
RUN useradd -m -u 1000 appuser && \
    chown -R appuser:appuser /app
USER appuser

EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

**App Runner Configuration:**
- CPU: 1 vCPU (1024 units)
- Memory: 2 GB (2048 MB)
- Port: 8000
- Health check: HTTP GET /
- Auto-scaling: 1-3 instances
- Max concurrency: 100 requests/instance

**Environment Variables:**
- `SECRET_KEY`: JWT signing key
- `DATABASE_URL`: SQLite connection string

**Responsibilities:**
- RESTful API endpoints
- Business logic processing
- Database operations
- Authentication/authorization
- Data validation

### 3. Amazon ECR (Container Registry)

**Configuration:**
- Repository type: Private
- Image tag mutability: Immutable
- Scan on push: Enabled
- Encryption: AES256

**Lifecycle Policy:**
```json
{
  "rules": [{
    "rulePriority": 1,
    "description": "Keep last 5 images",
    "selection": {
      "tagStatus": "any",
      "countType": "imageCountMoreThan",
      "countNumber": 5
    },
    "action": {
      "type": "expire"
    }
  }]
}
```

**Repositories:**
1. `fast-blog-backend` - Backend Docker images
2. `fast-blog-frontend` - Frontend Docker images

### 4. IAM Roles and Policies

**ECR Access Role:**
```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {
      "Service": "build.apprunner.amazonaws.com"
    },
    "Action": "sts:AssumeRole"
  }]
}
```

Attached Policy: `AWSAppRunnerServicePolicyForECRAccess`

**Instance Role:**
```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {
      "Service": "tasks.apprunner.amazonaws.com"
    },
    "Action": "sts:AssumeRole"
  }]
}
```

Custom Policy: CloudWatch Logs access

### 5. Route 53 (DNS Management)

**Hosted Zone:**
- Domain: `my-projects-aws.site`
- Type: Public
- Nameservers: 4 AWS nameservers

**DNS Records:**
1. Frontend: `my-projects-aws.site` → App Runner frontend
2. Backend: `api.my-projects-aws.site` → App Runner backend
3. Validation records: CNAME records for ACM certificate validation

### 6. AWS Certificate Manager (ACM)

**Certificate Configuration:**
- Type: Public SSL/TLS certificate
- Validation: DNS validation
- Domains: 
  - `my-projects-aws.site`
  - `www.my-projects-aws.site`
  - `api.my-projects-aws.site`
  - `www.api.my-projects-aws.site`
- Auto-renewal: Enabled
- Managed by: App Runner (automatic)

## 🔒 Security Architecture

### Network Security

```
┌─────────────────────────────────────────────────────────────┐
│                    Internet (Public)                        │
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ HTTPS Only (443)
                         │ TLS 1.2+
                         ▼
┌─────────────────────────────────────────────────────────────┐
│              App Runner Managed Load Balancer               │
│              - DDoS protection                              │
│              - SSL termination                              │
│              - Health checks                                │
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ HTTP (internal)
                         ▼
┌─────────────────────────────────────────────────────────────┐
│              App Runner Managed VPC                         │
│              - Private networking                           │
│              - No inbound access                            │
│              - Outbound internet access                     │
│                                                             │
│  ┌──────────────────┐         ┌──────────────────┐         │
│  │  Frontend        │         │  Backend         │         │
│  │  Containers      │────────▶│  Containers      │         │
│  │                  │  HTTPS  │                  │         │
│  └──────────────────┘         └──────────────────┘         │
└─────────────────────────────────────────────────────────────┘
```

### IAM Security Model

```
Developer
    │
    ├─ AWS CLI (with credentials)
    │
    ▼
Terraform
    │
    ├─ Creates IAM Roles
    │
    ▼
┌─────────────────────────────────────┐
│  ECR Access Role                    │
│  - Pull images from ECR             │
│  - Used by: App Runner build        │
└─────────────────────────────────────┘
    │
    ▼
┌─────────────────────────────────────┐
│  Instance Role                      │
│  - CloudWatch Logs access           │
│  - Used by: App Runner containers   │
└─────────────────────────────────────┘
```

### Data Security

**At Rest:**
- ECR images: AES256 encryption
- Environment variables: Encrypted in App Runner
- Database: File-based (SQLite) in container

**In Transit:**
- External: HTTPS/TLS 1.2+
- Internal: HTTP (within App Runner VPC)
- API calls: HTTPS between services

## 📊 Scaling Architecture

### Auto-Scaling Configuration

**Frontend Service:**
```
Min instances: 1
Max instances: 3
Max concurrency: 100 requests/instance

Scaling triggers:
- CPU utilization > 70%
- Request count > 80 requests/instance
- Response time > 500ms
```

**Backend Service:**
```
Min instances: 1
Max instances: 3
Max concurrency: 100 requests/instance

Scaling triggers:
- CPU utilization > 70%
- Request count > 80 requests/instance
- Response time > 500ms
```

### Scaling Behavior

```
Traffic Pattern:

Low Traffic (0-100 req/min)
├─ Frontend: 1 instance
└─ Backend: 1 instance

Medium Traffic (100-300 req/min)
├─ Frontend: 2 instances
└─ Backend: 2 instances

High Traffic (300+ req/min)
├─ Frontend: 3 instances
└─ Backend: 3 instances

Scale-down delay: 5 minutes
```

## 🔄 Deployment Architecture

### CI/CD Flow (Manual)

```
Developer Workstation
    │
    ├─ 1. Code changes
    │
    ▼
Git Repository
    │
    ├─ 2. Build Docker images
    │
    ▼
Docker Build
    │
    ├─ 3. Tag images
    │
    ▼
AWS ECR
    │
    ├─ 4. Push images
    │
    ▼
Terraform Apply
    │
    ├─ 5. Update infrastructure
    │
    ▼
App Runner
    │
    ├─ 6. Pull new images
    ├─ 7. Deploy containers
    ├─ 8. Health checks
    └─ 9. Route traffic
```

### Deployment Strategy

**Blue-Green Deployment (App Runner Managed):**
1. New version deployed to new instances
2. Health checks performed
3. Traffic gradually shifted to new version
4. Old version kept for rollback
5. Old version terminated after success

## 📈 Monitoring Architecture

### CloudWatch Integration

```
App Runner Services
    │
    ├─ Application Logs
    ├─ Access Logs
    ├─ System Metrics
    │
    ▼
CloudWatch Logs
    │
    ├─ Log Groups:
    │   ├─ /aws/apprunner/fast-blog-backend/service
    │   └─ /aws/apprunner/fast-blog-frontend/service
    │
    ▼
CloudWatch Metrics
    │
    ├─ CPU Utilization
    ├─ Memory Utilization
    ├─ Request Count
    ├─ Response Time
    ├─ HTTP Status Codes
    └─ Active Instances
```

### Health Checks

**Frontend:**
- Protocol: HTTP
- Path: `/`
- Interval: 10 seconds
- Timeout: 5 seconds
- Healthy threshold: 1
- Unhealthy threshold: 5

**Backend:**
- Protocol: HTTP
- Path: `/`
- Interval: 10 seconds
- Timeout: 5 seconds
- Healthy threshold: 1
- Unhealthy threshold: 5

## 🏗️ Terraform Architecture

### Module Structure

```
terraform/
├── modules/
│   ├── ecr/
│   │   ├── main.tf          # ECR resources
│   │   ├── variables.tf     # Input variables
│   │   └── outputs.tf       # Output values
│   │
│   ├── iam/
│   │   ├── main.tf          # IAM roles and policies
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── app_runner/
│   │   ├── main.tf          # App Runner services
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── dns/
│       ├── main.tf          # Route 53 resources
│       ├── variables.tf
│       └── outputs.tf
│
└── environments/
    └── dev/
        ├── main.tf          # Module orchestration
        ├── variables.tf     # Environment variables
        ├── outputs.tf       # Environment outputs
        └── terraform.tfvars # Configuration values
```

### Resource Dependencies

```
ECR Repositories
    │
    ▼
IAM Roles
    │
    ▼
App Runner Services
    │
    ├─ Custom Domain Associations
    │
    ▼
Route 53 Hosted Zone
    │
    └─ DNS Records (manual)
```

## 💾 Data Architecture

### Current State (SQLite)

```
Backend Container
    │
    └─ SQLite Database (sql_app.db)
        │
        ├─ Users table
        ├─ Blogs table
        └─ Sessions table

Limitations:
- Data lost on container restart
- No data persistence
- Single instance only
- Not suitable for production
```

### Future State (RDS PostgreSQL)

```
Backend Containers (1-3)
    │
    │ Connection pooling
    ▼
Amazon RDS PostgreSQL
    │
    ├─ Multi-AZ deployment
    ├─ Automated backups
    ├─ Point-in-time recovery
    └─ Read replicas (optional)

Benefits:
- Data persistence
- High availability
- Automatic backups
- Scalability
```

## 🌍 Regional Architecture

### Current Deployment

```
Region: us-east-1 (N. Virginia)
    │
    ├─ ECR Repositories
    ├─ App Runner Services
    ├─ Route 53 (Global)
    └─ ACM Certificates
```

### Multi-Region (Future)

```
Route 53 (Global)
    │
    ├─ Health checks
    ├─ Failover routing
    │
    ├─ Primary: us-east-1
    │   ├─ App Runner Services
    │   ├─ ECR Repositories
    │   └─ RDS Primary
    │
    └─ Secondary: us-west-2
        ├─ App Runner Services
        ├─ ECR Repositories (replicated)
        └─ RDS Read Replica
```

## 📊 Performance Architecture

### Latency Optimization

```
User Request
    │
    ├─ DNS Resolution (Route 53): ~10-50ms
    ├─ TLS Handshake: ~50-100ms
    ├─ App Runner Processing: ~50-200ms
    └─ Database Query: ~5-20ms
    
Total: ~115-370ms (typical)
```

### Caching Strategy (Future)

```
User
    │
    ▼
CloudFront CDN
    │
    ├─ Static assets (cached)
    │
    ▼
App Runner Frontend
    │
    ▼
ElastiCache (Redis)
    │
    ├─ API responses (cached)
    │
    ▼
App Runner Backend
    │
    ▼
RDS PostgreSQL
```

## 🔧 Disaster Recovery

### Backup Strategy

**Current:**
- ECR images: Retained (last 5)
- Terraform state: Local file
- Application code: Git repository

**Recommended:**
- Terraform state: S3 backend with versioning
- Database backups: RDS automated backups
- Configuration: Parameter Store/Secrets Manager
- Disaster recovery plan: Multi-region deployment

### Recovery Time Objectives

| Component | RTO | RPO |
|-----------|-----|-----|
| App Runner Services | ~5 min | 0 (stateless) |
| ECR Images | ~1 min | 0 (immutable) |
| Route 53 | ~1 min | 0 (global) |
| Database (SQLite) | N/A | N/A (ephemeral) |
| Database (RDS future) | ~15 min | ~5 min |

## 📝 Architecture Decisions

### Why App Runner?
- ✅ Fully managed (no server management)
- ✅ Auto-scaling built-in
- ✅ Simple deployment model
- ✅ Cost-effective for low-medium traffic
- ✅ Integrated load balancing and HTTPS

### Why Not ECS/EKS?
- ❌ More complex setup
- ❌ Requires VPC configuration
- ❌ Manual load balancer setup
- ❌ Higher operational overhead
- ❌ More expensive for small workloads

### Why SQLite (Current)?
- ✅ Simple setup
- ✅ No additional costs
- ✅ Good for development/testing
- ❌ Not persistent
- ❌ Not suitable for production

### Why Terraform?
- ✅ Infrastructure as Code
- ✅ Version control
- ✅ Reproducible deployments
- ✅ Multi-cloud support
- ✅ Large community

## 🎯 Architecture Best Practices

### Implemented
- ✅ Microservices architecture
- ✅ Infrastructure as Code
- ✅ Least-privilege IAM
- ✅ HTTPS everywhere
- ✅ Auto-scaling
- ✅ Health checks
- ✅ Container security
- ✅ Cost optimization

### Future Improvements
- [ ] Database persistence (RDS)
- [ ] Caching layer (ElastiCache)
- [ ] CDN (CloudFront)
- [ ] Secrets management
- [ ] Multi-region deployment
- [ ] Advanced monitoring
- [ ] CI/CD automation
- [ ] Blue-green deployments

---

**Document Version**: 1.0  
**Last Updated**: December 24, 2024  
**Architecture Owner**: James (Cloud Engineer)
