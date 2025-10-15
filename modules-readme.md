## Modules overview

This repository includes composable Terraform modules. Below are the primary inputs/outputs at a glance. Refer to each module's source for full details.

### `vpc`

- Inputs
  - `name` (string): Name prefix for resources
  - `vpc_cidr` (string): VPC CIDR, e.g. `10.0.0.0/16`
  - `az_count` (number): Number of AZs to use
  - `public_subnet_cidrs` (list(string))
  - `private_subnet_cidrs` (list(string))
  - `nat_gateway_per_az` (bool, default false): One NAT per AZ or single NAT
  - `enable_vpc_endpoints` (bool, default true): S3 (gateway) and common interface endpoints
  - `tags` (map(string)): Common tags
- Outputs
  - `vpc_id`
  - `public_subnet_ids`
  - `private_subnet_ids`
  - `private_route_table_ids`
  - `endpoint_security_group_id`
  - `s3_gateway_endpoint_id`
  - `interface_endpoint_ids` (map)

### `alb`

- Inputs
  - `vpc_id`, `public_subnet_ids`, `alb_name`
  - `certificate_arn` (string): ACM cert for 443 (optional; enables HTTPS listener if set)
  - `enable_access_logs` (bool) + `access_logs_bucket` (string)
  - `security_group_ingress_cidrs` (list(string))
  - `target_groups` (map(object)): Define one or more target groups
  - `tags` (map(string))
- Outputs
  - `alb_arn`, `alb_dns_name`, `security_group_id`
  - `listener_arn_http`, `listener_arn_https`
  - `target_group_arns` (map)

### `ecs-cluster`

- Inputs
  - `cluster_name`
  - `private_subnet_ids`
  - `service_security_group_ids` (list(string))
  - `assign_public_ip` (bool)
  - `log_retention_days` (number)
  - `services` (map(object)): Define each service (image, cpu/mem, port, env, secrets, target group, etc.)
  - `tags` (map(string))
- Outputs
  - `cluster_arn`
  - `service_arns` (map)
  - `task_definition_arns` (map)
  - `log_group_names` (map)

### `rds`

- Inputs
  - `vpc_id`, `private_subnet_ids`
  - `engine` (default `aurora-postgresql`), `engine_version`
  - `db_name`, `master_username`, `master_password` (optional)
  - `instance_count` (number, default 2)
  - `min_capacity`, `max_capacity` (Serverless v2 ACUs)
  - `allowed_security_group_ids` (list(string))
  - `deletion_protection`, `backup_retention_days`
- Outputs
  - `cluster_arn`, `cluster_endpoint`, `reader_endpoint`
  - `security_group_id`, `secret_arn`

### `s3-cloudfront`

- Inputs
  - `bucket_name`
  - `acm_certificate_arn` (in `us-east-1`)
  - `domain_name` (optional; Route53 not managed here)
  - `enable_logging`, `log_bucket_name`
  - `price_class`
  - `tags`
- Outputs
  - `bucket_name`, `distribution_id`, `distribution_domain_name`


