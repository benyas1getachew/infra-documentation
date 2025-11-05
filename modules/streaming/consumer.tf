# stream consumer service. runs on ecs, reads from kafka.
# TODO consumer iam + checkpoint table

resource "aws_ecs_task_definition" "consumer" {
  family                   = "${local.name}-consumer"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512

  container_definitions = jsonencode([{
    name      = "consumer"
    image     = "placeholder/stream-consumer:latest" # TODO real image
    essential = true
    environment = [
      { name = "KAFKA_BOOTSTRAP", value = aws_msk_cluster.this.bootstrap_brokers },
    ]
  }])

  tags = var.tags
}

# not wired up yet
# resource "aws_ecs_service" "consumer" {
#   name            = "${local.name}-consumer"
#   cluster         = var.cluster_arn
#   task_definition = aws_ecs_task_definition.consumer.arn
#   desired_count   = 1
#   network_configuration {
#     subnets         = var.subnet_ids
#     security_groups = [var.security_group_id]
#   }
# }
