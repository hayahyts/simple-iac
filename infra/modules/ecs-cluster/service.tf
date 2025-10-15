resource "aws_ecs_service" "this" {
  for_each = var.services

  name            = "${var.cluster_name}-${each.key}"
  cluster         = aws_ecs_cluster.this.id
  desired_count   = each.value.desired_count
  force_new_deployment = true

  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = var.on_demand_weight
  }

  capacity_provider_strategy {
    capacity_provider = "FARGATE_SPOT"
    weight            = var.spot_weight
  }

  network_configuration {
    subnets         = var.private_subnet_ids
    security_groups = [aws_security_group.service.id]
    assign_public_ip = var.assign_public_ip
  }

  task_definition = aws_ecs_task_definition.this[each.key].arn

  dynamic "load_balancer" {
    for_each = try(each.value.target_group_arn, "") != "" ? [1] : []
    content {
      target_group_arn = each.value.target_group_arn
      container_name   = each.key
      container_port   = each.value.port
    }
  }

  health_check_grace_period_seconds = try(each.value.health_check_grace_seconds, 60)

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  lifecycle {
    ignore_changes = [desired_count]
  }

  tags = var.tags
}


