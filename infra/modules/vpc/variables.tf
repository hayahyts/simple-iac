variable "name" {
  description = "Name prefix for VPC resources"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR, e.g. 10.0.0.0/16"
  type        = string
}

variable "az_count" {
  description = "Number of AZs to use"
  type        = number
}

variable "public_subnet_cidrs" {
  description = "List of public subnet CIDRs, length should equal az_count"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "List of private subnet CIDRs, length should equal az_count"
  type        = list(string)
}

variable "nat_gateway_per_az" {
  description = "If true, create one NAT gateway per AZ; otherwise a single shared NAT"
  type        = bool
  default     = false
}

variable "enable_vpc_endpoints" {
  description = "Create S3 gateway and common interface endpoints"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags to apply"
  type        = map(string)
  default     = {}
}


