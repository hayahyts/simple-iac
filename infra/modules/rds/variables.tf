variable "name" {
  description = "Name prefix for RDS resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs"
  type        = list(string)
}

variable "engine" {
  description = "Aurora engine"
  type        = string
  default     = "aurora-postgresql"
}

variable "engine_version" {
  description = "Aurora engine version"
  type        = string
  default     = "15.3"
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "app"
}

variable "master_username" {
  description = "Master username"
  type        = string
  default     = "app"
}

variable "master_password" {
  description = "Master password (optional if using secrets manager)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "instance_count" {
  description = "Number of instances in cluster"
  type        = number
  default     = 2
}

variable "min_capacity" {
  description = "Serverless v2 min ACUs"
  type        = number
  default     = 0.5
}

variable "max_capacity" {
  description = "Serverless v2 max ACUs"
  type        = number
  default     = 2
}

variable "allowed_security_group_ids" {
  description = "Security groups allowed to access the DB"
  type        = list(string)
  default     = []
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = true
}

variable "backup_retention_days" {
  description = "Backup retention days"
  type        = number
  default     = 7
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}


