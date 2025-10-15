output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = [for s in aws_subnet.private : s.id]
}

output "private_route_table_ids" {
  description = "Private route table IDs"
  value       = var.nat_gateway_per_az ? [for rt in aws_route_table.private : rt.id] : [aws_route_table.private[0].id]
}

output "endpoint_security_group_id" {
  description = "Security group ID used by interface endpoints"
  value       = aws_security_group.endpoints.id
}

output "s3_gateway_endpoint_id" {
  description = "S3 gateway endpoint ID"
  value       = try(aws_vpc_endpoint.s3[0].id, null)
}

output "interface_endpoint_ids" {
  description = "Map of interface endpoint IDs by service"
  value       = { for k, v in aws_vpc_endpoint.interface : k => v.id }
}


