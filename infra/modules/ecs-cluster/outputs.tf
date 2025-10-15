output "cluster_arn" {
  description = "ECS cluster ARN"
  value       = aws_ecs_cluster.this.arn
}

output "service_security_group_id" {
  description = "Security group ID for ECS services"
  value       = aws_security_group.service.id
}

output "service_arns" {
  description = "Map of ECS service ARNs"
  value       = { for k, v in aws_ecs_service.this : k => v.arn }
}

output "task_definition_arns" {
  description = "Map of ECS task definition ARNs"
  value       = { for k, v in aws_ecs_task_definition.this : k => v.arn }
}

output "log_group_names" {
  description = "Map of CloudWatch log group names"
  value       = { for k, v in aws_cloudwatch_log_group.service : k => v.name }
}


