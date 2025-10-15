output "cluster_arn" {
  value       = aws_rds_cluster.this.arn
  description = "RDS cluster ARN"
}

output "cluster_endpoint" {
  value       = aws_rds_cluster.this.endpoint
  description = "Writer endpoint"
}

output "reader_endpoint" {
  value       = aws_rds_cluster.this.reader_endpoint
  description = "Reader endpoint"
}

output "security_group_id" {
  value       = aws_security_group.db.id
  description = "DB security group ID"
}


