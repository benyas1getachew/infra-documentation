# grafana + prometheus as ecs services. they need to reach each other, but putting
# the cross-references inline made the two sgs depend on each other and terraform
# couldn't build the graph. split the cross rules out into standalone resources.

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

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}

# grafana queries prometheus
resource "aws_security_group_rule" "grafana_to_prometheus" {
  type                     = "ingress"
  from_port                = 9090
  to_port                  = 9090
  protocol                 = "tcp"
  security_group_id        = aws_security_group.prometheus.id
  source_security_group_id = aws_security_group.grafana.id
}

# prometheus scrapes grafana metrics
resource "aws_security_group_rule" "prometheus_to_grafana" {
  type                     = "ingress"
  from_port                = 3000
  to_port                  = 3000
  protocol                 = "tcp"
  security_group_id        = aws_security_group.grafana.id
  source_security_group_id = aws_security_group.prometheus.id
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

# the stock image ships a prometheus.yml that scrapes itself, so this comes up
# healthy with no extra config. TODO: real scrape config, only self-scrapes for now
resource "aws_ecs_task_definition" "prometheus" {
  family                   = "${local.name}-prometheus"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512

  container_definitions = jsonencode([{
    name         = "prometheus"
    image        = "prom/prometheus:v2.54.1"
    essential    = true
    portMappings = [{ containerPort = 9090, protocol = "tcp" }]
  }])

  tags = var.tags
}

resource "aws_ecs_service" "prometheus" {
  name            = "${local.name}-prometheus"
  cluster         = var.cluster_arn
  task_definition = aws_ecs_task_definition.prometheus.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = var.subnet_ids
    security_groups = [aws_security_group.prometheus.id]
  }
}
