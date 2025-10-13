# wip - stream consumer service. runs on ecs, pulls from the kinesis stream.
# still need to: add the iam policy for kinesis:GetRecords, sort out the
# consumer image, and double check the subnets are actually the private ones.
# TODO consumer iam + checkpoint table

variable "subnet_ids" {
  type    = list(string)
  default = []
}

variable "security_group_id" {
  type    = string
  default = ""
}

variable "cluster_arn" {
  type    = string
  default = ""
}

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
      { name = "STREAM_NAME", value = aws_kinesis_stream.events.name },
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
