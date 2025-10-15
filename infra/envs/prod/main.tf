provider "aws" {
  region = var.region
  default_tags {
    tags = var.tags
  }
}

module "vpc" {
  source = "../../modules/vpc"

  name                  = var.name_prefix
  vpc_cidr              = var.vpc_cidr
  az_count              = var.az_count
  public_subnet_cidrs   = var.public_subnet_cidrs
  private_subnet_cidrs  = var.private_subnet_cidrs
  nat_gateway_per_az    = var.nat_gateway_per_az
  enable_vpc_endpoints  = var.enable_vpc_endpoints
  tags                  = var.tags
}

module "alb" {
  source = "../../modules/alb"

  vpc_id                 = module.vpc.vpc_id
  public_subnet_ids      = module.vpc.public_subnet_ids
  alb_name               = var.name_prefix
  certificate_arn        = var.alb_certificate_arn
  security_group_ingress_cidrs = var.alb_ingress_cidrs
  target_groups          = var.alb_target_groups
  default_target_group_key = var.alb_default_tg_key
  tags                   = var.tags
}

module "ecs" {
  source = "../../modules/ecs-cluster"

  cluster_name               = "${var.name_prefix}-cluster"
  vpc_id                     = module.vpc.vpc_id
  private_subnet_ids         = module.vpc.private_subnet_ids
  ingress_security_group_ids = [module.alb.security_group_id]
  services = {
    for k, v in var.service_defs : k => merge(v, {
      target_group_arn = lookup(module.alb.target_group_arns, k, null)
    })
  }
  tags = var.tags
}

module "rds" {
  source = "../../modules/rds"

  name                       = var.name_prefix
  vpc_id                     = module.vpc.vpc_id
  private_subnet_ids         = module.vpc.private_subnet_ids
  engine                     = var.db_engine
  engine_version             = var.db_engine_version
  db_name                    = var.db_name
  master_username            = var.db_master_username
  master_password            = var.db_master_password
  instance_count             = var.db_instance_count
  min_capacity               = var.db_min_acu
  max_capacity               = var.db_max_acu
  allowed_security_group_ids = [module.ecs.service_security_group_id]
  tags                       = var.tags
}

module "frontend" {
  source = "../../modules/s3-cloudfront"

  bucket_name         = var.frontend_bucket_name
  acm_certificate_arn = var.cf_certificate_arn
  domain_name         = var.frontend_domain
  tags                = var.tags
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "db_endpoint" {
  value = module.rds.cluster_endpoint
}

output "frontend_domain" {
  value = module.frontend.distribution_domain_name
}


