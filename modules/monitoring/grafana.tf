# grafana + prometheus as ecs services. grafana scrapes prometheus, and prometheus
# scrapes grafana's own metrics endpoint, so the two sgs reference each other.

resource "aws_security_group" "grafana" {
  name_prefix = "${local.name}-grafana-"
  vpc_id      = var.vpc_id
  description = "grafana"

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  # let prometheus reach grafana metrics
  ingress {
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.prometheus.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}

resource "aws_security_group" "prometheus" {
  name_prefix = "${local.name}-prometheus-"
  vpc_id      = var.vpc_id
  description = "prometheus"

  # grafana queries prometheus
  ingress {
    from_port       = 9090
    to_port         = 9090
    protocol        = "tcp"
    security_groups = [aws_security_group.grafana.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}

resource "aws_ecs_task_definition" "grafana" {
  family                   = "${local.name}-grafana"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512

  container_definitions = jsonencode([{
    name         = "grafana"
    image        = "grafana/grafana:11.2.0"
    essential    = true
    portMappings = [{ containerPort = 3000, protocol = "tcp" }]
  }])

  tags = var.tags
}

resource "aws_ecs_service" "grafana" {
  name            = "${local.name}-grafana"
  cluster         = var.cluster_arn
  task_definition = aws_ecs_task_definition.grafana.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = var.subnet_ids
    security_groups = [aws_security_group.grafana.id]
  }
}
