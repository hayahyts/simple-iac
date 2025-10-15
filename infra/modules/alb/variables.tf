variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB"
  type        = list(string)
}

variable "alb_name" {
  description = "Name prefix for ALB and related resources"
  type        = string
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS. If empty, HTTPS listener is not created."
  type        = string
  default     = ""
}

variable "enable_access_logs" {
  description = "Enable ALB access logs"
  type        = bool
  default     = false
}

variable "access_logs_bucket" {
  description = "S3 bucket name for ALB access logs"
  type        = string
  default     = ""
}

variable "security_group_ingress_cidrs" {
  description = "List of CIDR blocks allowed to access the ALB"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "target_groups" {
  description = "Map of target groups by key"
  type = map(object({
    port                 = number
    protocol             = string
    target_type          = string
    health_check_path    = string
    deregistration_delay = number
    slow_start           = number
  }))
  default = {}
}

variable "default_target_group_key" {
  description = "Key in target_groups to use as the default listener action"
  type        = string
}

variable "tags" {
  description = "Common tags to apply"
  type        = map(string)
  default     = {}
}


