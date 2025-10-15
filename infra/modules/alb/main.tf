resource "aws_security_group" "alb" {
  name        = "${var.alb_name}-alb-sg"
  description = "ALB security group"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = toset(var.security_group_ingress_cidrs)
    content {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
      description = "Allow HTTP"
    }
  }

  dynamic "ingress" {
    for_each = var.certificate_arn != "" ? toset(var.security_group_ingress_cidrs) : []
    content {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
      description = "Allow HTTPS"
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.alb_name}-alb-sg"
  })
}

resource "aws_lb" "this" {
  name               = "${var.alb_name}-alb"
  load_balancer_type = "application"
  internal           = false
  subnets            = var.public_subnet_ids
  security_groups    = [aws_security_group.alb.id]

  dynamic "access_logs" {
    for_each = var.enable_access_logs && var.access_logs_bucket != "" ? [1] : []
    content {
      bucket  = var.access_logs_bucket
      enabled = true
    }
  }

  tags = merge(var.tags, {
    Name = "${var.alb_name}-alb"
  })
}

locals {
  tg_defaults = {
    deregistration_delay = 300
    slow_start           = 0
    protocol             = "HTTP"
    target_type          = "ip"
    health_check_path    = "/"
  }
}

resource "aws_lb_target_group" "this" {
  for_each = var.target_groups

  name     = "${var.alb_name}-${each.key}"
  vpc_id   = var.vpc_id
  port     = try(each.value.port, 80)
  protocol = try(each.value.protocol, local.tg_defaults.protocol)
  target_type = try(each.value.target_type, local.tg_defaults.target_type)

  deregistration_delay = try(each.value.deregistration_delay, local.tg_defaults.deregistration_delay)
  slow_start           = try(each.value.slow_start, local.tg_defaults.slow_start)

  health_check {
    path = try(each.value.health_check_path, local.tg_defaults.health_check_path)
  }

  tags = merge(var.tags, {
    Name = "${var.alb_name}-${each.key}"
  })
}

resource "aws_lb_listener" "http_redirect" {
  count             = var.certificate_arn != "" ? 1 : 0
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener" "http_forward" {
  count             = var.certificate_arn == "" ? 1 : 0
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[var.default_target_group_key].arn
  }
}

resource "aws_lb_listener" "https" {
  count             = var.certificate_arn != "" ? 1 : 0
  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[var.default_target_group_key].arn
  }
}


