variable "cluster_name" {
  description = "ECS cluster name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for security groups"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for services"
  type        = list(string)
}

variable "ingress_security_group_ids" {
  description = "Security group IDs allowed to reach services (e.g., ALB SG)"
  type        = list(string)
  default     = []
}

variable "assign_public_ip" {
  description = "Assign public IP to tasks"
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "CloudWatch log retention"
  type        = number
  default     = 30
}

variable "on_demand_weight" {
  description = "Default capacity provider weight for FARGATE"
  type        = number
  default     = 1
}

variable "spot_weight" {
  description = "Default capacity provider weight for FARGATE_SPOT"
  type        = number
  default     = 2
}

variable "services" {
  description = "Map of ECS services"
  type = map(object({
    image                        = string
    cpu                          = number
    memory                       = number
    port                         = number
    desired_count                = number
    env                          = map(string)
    secrets                      = list(object({ name = string, valueFrom = string }))
    target_group_arn             = optional(string, "")
    health_check_grace_seconds   = optional(number, 60)
  }))
  default = {}
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}


