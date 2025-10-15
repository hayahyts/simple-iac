locals {
  service_ports = distinct([for k, s in var.services : s.port])
}

resource "aws_ecs_cluster" "this" {
  name = var.cluster_name

  tags = merge(var.tags, {
    Name = var.cluster_name
  })
}

resource "aws_ecs_cluster_capacity_providers" "this" {
  cluster_name = aws_ecs_cluster.this.name

  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  default_capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = var.on_demand_weight
  }

  default_capacity_provider_strategy {
    capacity_provider = "FARGATE_SPOT"
    weight            = var.spot_weight
  }
}

resource "aws_security_group" "service" {
  name        = "${var.cluster_name}-svc-sg"
  description = "ECS services security group"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.cluster_name}-svc-sg"
  })
}

locals {
  ingress_pairs = flatten([
    for p in local.service_ports : [for sg in var.ingress_security_group_ids : {
      port = p
      sg   = sg
    }]
  ])
}

resource "aws_security_group_rule" "ingress_from_sg" {
  for_each = { for i, pair in local.ingress_pairs : i => pair }

  type                     = "ingress"
  from_port                = each.value.port
  to_port                  = each.value.port
  protocol                 = "tcp"
  source_security_group_id = each.value.sg
  security_group_id        = aws_security_group.service.id
  description              = "Allow from upstream SG"
}


