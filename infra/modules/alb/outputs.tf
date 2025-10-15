output "alb_arn" {
  value       = aws_lb.this.arn
  description = "ALB ARN"
}

output "alb_dns_name" {
  value       = aws_lb.this.dns_name
  description = "ALB DNS name"
}

output "security_group_id" {
  value       = aws_security_group.alb.id
  description = "ALB security group ID"
}

output "listener_arn_http" {
  value       = try(aws_lb_listener.http_redirect[0].arn, aws_lb_listener.http_forward[0].arn, null)
  description = "HTTP listener ARN"
}

output "listener_arn_https" {
  value       = try(aws_lb_listener.https[0].arn, null)
  description = "HTTPS listener ARN (if enabled)"
}

output "target_group_arns" {
  value       = { for k, v in aws_lb_target_group.this : k => v.arn }
  description = "Map of target group ARNs"
}


