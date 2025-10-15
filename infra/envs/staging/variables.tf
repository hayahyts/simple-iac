variable "region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "name_prefix" {
  type        = string
  description = "Name prefix for resources"
  default     = "sika-staging"
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR"
  default     = "10.1.0.0/16"
}

variable "az_count" {
  type        = number
  description = "Number of AZs"
  default     = 1
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public subnet CIDRs"
  default     = ["10.1.0.0/24", "10.1.1.0/24"]
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Private subnet CIDRs"
  default     = ["10.1.10.0/24", "10.1.11.0/24"]
}

variable "nat_gateway_per_az" {
  type        = bool
  description = "Create one NAT per AZ"
  default     = false
}

variable "enable_vpc_endpoints" {
  type        = bool
  description = "Enable common VPC endpoints"
  default     = true
}

variable "alb_certificate_arn" {
  type        = string
  description = "ACM certificate ARN for ALB HTTPS"
  default     = ""
}

variable "alb_ingress_cidrs" {
  type        = list(string)
  description = "Ingress CIDRs for ALB"
  default     = ["0.0.0.0/0"]
}

variable "alb_target_groups" {
  description = "ALB target groups map"
  type = map(object({
    port                 = number
    protocol             = string
    target_type          = string
    health_check_path    = string
    deregistration_delay = number
    slow_start           = number
  }))
  default = {
    orders = {
      port                 = 8080
      protocol             = "HTTP"
      target_type          = "ip"
      health_check_path    = "/actuator/health"
      deregistration_delay = 60
      slow_start           = 0
    }
    payments = {
      port                 = 8080
      protocol             = "HTTP"
      target_type          = "ip"
      health_check_path    = "/actuator/health"
      deregistration_delay = 60
      slow_start           = 0
    }
  }
}

variable "alb_default_tg_key" {
  type        = string
  description = "Default target group key"
  default     = "orders"
}

variable "tags" {
  type        = map(string)
  description = "Common tags"
  default     = {
    Application = "sika-aggregator"
    Environment = "staging"
  }
}

variable "service_defs" {
  description = "Service definitions for ECS (without target_group_arn)"
  type = map(object({
    image                      = string
    cpu                        = number
    memory                     = number
    port                       = number
    desired_count              = number
    env                        = map(string)
    secrets                    = list(object({ name = string, valueFrom = string }))
    health_check_grace_seconds = optional(number, 60)
  }))
  default = {
    orders = {
      image         = "public.ecr.aws/docker/library/nginx:stable" # CHANGE_ME
      cpu           = 256
      memory        = 512
      port          = 8080
      desired_count = 1
      env           = {}
      secrets       = []
    }
    payments = {
      image         = "public.ecr.aws/docker/library/nginx:stable" # CHANGE_ME
      cpu           = 256
      memory        = 512
      port          = 8080
      desired_count = 1
      env           = {}
      secrets       = []
    }
  }
}

variable "db_engine" {
  type        = string
  description = "Aurora engine"
  default     = "aurora-postgresql"
}

variable "db_engine_version" {
  type        = string
  description = "Aurora engine version"
  default     = "15.3"
}

variable "db_name" {
  type        = string
  description = "Initial DB name"
  default     = "app"
}

variable "db_master_username" {
  type        = string
  description = "Master username"
  default     = "app"
}

variable "db_master_password" {
  type        = string
  description = "Master password (use secrets in prod)"
  default     = ""
  sensitive   = true
}

variable "db_instance_count" {
  type        = number
  description = "Aurora instances"
  default     = 2
}

variable "db_min_acu" {
  type        = number
  description = "Serverless v2 min ACUs"
  default     = 0.5
}

variable "db_max_acu" {
  type        = number
  description = "Serverless v2 max ACUs"
  default     = 2
}

variable "frontend_bucket_name" {
  type        = string
  description = "S3 bucket for Next.js static site"
  default     = "sika-frontend-staging-CHANGE-ME"
}

variable "cf_certificate_arn" {
  type        = string
  description = "ACM cert ARN in us-east-1 for CloudFront"
  default     = ""
}

variable "frontend_domain" {
  type        = string
  description = "Optional custom domain for CloudFront"
  default     = ""
}


