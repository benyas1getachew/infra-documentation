# stream consumer service. runs on ecs, reads from kafka.

data "aws_iam_policy_document" "consumer_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "consumer" {
  name               = "${local.name}-consumer"
  assume_role_policy = data.aws_iam_policy_document.consumer_assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "consumer" {
  name = "kafka-read"
  role = aws_iam_role.consumer.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["kafka-cluster:Connect", "kafka-cluster:ReadData", "kafka-cluster:DescribeTopic"]
      Resource = "${aws_msk_cluster.this.arn}*"
    }]
  })
}

resource "aws_ecs_task_definition" "consumer" {
  family                   = "${local.name}-consumer"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512
  task_role_arn            = aws_iam_role.consumer.arn

  container_definitions = jsonencode([{
    name      = "consumer"
    image     = "placeholder/stream-consumer:latest" # TODO swap for the real image once it's built
    essential = true
    environment = [
      { name = "KAFKA_BOOTSTRAP", value = aws_msk_cluster.this.bootstrap_brokers },
      { name = "CONSUMER_GROUP", value = "${local.name}-processors" },
    ]
  }])

  tags = var.tags
}

resource "aws_ecs_service" "consumer" {
  name            = "${local.name}-consumer"
  cluster         = var.cluster_arn
  task_definition = aws_ecs_task_definition.consumer.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = var.subnet_ids
    security_groups = [var.security_group_id]
  }
}
