## Professional Terraform scaffold — Fargate + CloudFront

Production‑grade, cost‑conscious AWS infrastructure scaffold for:

- Two Spring Boot microservices (containerized, on ECS Fargate with FARGATE + FARGATE_SPOT)
- Next.js frontend (static on S3 behind CloudFront with OAC)
- Managed with Terraform modules, sensible defaults for security and cost
- Database: Aurora Serverless v2 (configurable)

### Highlights

- ECS Fargate with default capacity provider strategy balancing spot and on‑demand
- Public/Private subnets across AZs, optional 1‑NAT or 1‑per‑AZ strategy
- Private workload networking with VPC Interface Endpoints (ECR, Logs, Secrets Manager, etc.)
- ALB with HTTPS termination and HTTP→HTTPS redirect
- Aurora Serverless v2 with configurable ACUs and security group ingress control
- CloudFront + S3 with Origin Access Control (no public bucket)

### Repository layout

```
infra/
  modules/
    vpc/
      main.tf
      variables.tf
      outputs.tf
    ecs-cluster/
      main.tf
      task.tf
      service.tf
      variables.tf
      outputs.tf
    alb/
      main.tf
      variables.tf
      outputs.tf
    rds/
      main.tf
      variables.tf
      outputs.tf
    s3-cloudfront/
      main.tf
      variables.tf
      outputs.tf
  envs/
    prod/
      main.tf
      variables.tf
      backend.tf
    staging/
      main.tf
      variables.tf
      backend.tf
modules-readme.md
README.md
```

### Prerequisites

- Terraform >= 1.5
- An AWS account and credentials configured (AWS SSO or static keys)
- ACM certificate in `us-east-1` for CloudFront (or supply an existing ARN)
- Remote state S3 bucket + DynamoDB lock table (recommended; see `envs/.../backend.tf`)

### Quick start (prod)

1. Edit `infra/envs/prod/backend.tf` to point to your S3 state bucket and DynamoDB table.
2. Provide values for variables in `infra/envs/prod/variables.tf` or a `terraform.tfvars`.
3. Deploy:

```bash
cd infra/envs/prod
terraform init
terraform plan
terraform apply
```

### Cost‑control notes

- Default capacity strategy splits load across `FARGATE_SPOT` and `FARGATE`.
- VPC endpoints reduce NAT data transfer (you can also set a single NAT gateway).
- CloudFront caches static assets aggressively; S3 bucket is private.

### Security notes

- Private subnets for services and database
- ALB is internet‑facing; services only accept traffic from ALB security group
- Secrets via SSM/Secrets Manager (wire into ECS tasks as needed)

### Customization

- See `modules-readme.md` for module inputs/outputs and wire them in `envs/*/main.tf`.


