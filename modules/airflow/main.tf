# airflow on ecs fargate. originally tried mwaa (see commented block below) but
# localstack doesn't emulate mwaa at all, so apply/plan never worked locally.
# running the scheduler + webserver as ecs services instead.

locals {
  name = "dataplatform-${var.environment}-airflow"
}

# resource "aws_mwaa_environment" "this" {
#   name              = local.name
#   airflow_version   = "2.10.1"
#   dag_s3_path       = "dags/"
#   execution_role_arn = aws_iam_role.airflow.arn
#   source_bucket_arn = var.dag_bucket_arn
#   network_configuration {
#     security_group_ids = [var.security_group_id]
#     subnet_ids         = var.subnet_ids
#   }
# }

resource "aws_cloudwatch_log_group" "airflow" {
  name              = "/ecs/${local.name}"
  retention_in_days = 7
  tags              = var.tags
}

resource "aws_ecs_task_definition" "webserver" {
  family                   = "${local.name}-web"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 512
  memory                   = 1024
  execution_role_arn       = var.execution_role_arn

  container_definitions = jsonencode([{
    name      = "webserver"
    image     = "apache/airflow:2.10.1"
    command   = ["airflow", "webserver"]
    essential = true
    portMappings = [{ containerPort = 8080, protocol = "tcp" }]
    environment = [
      { name = "AIRFLOW__CORE__EXECUTOR", value = "LocalExecutor" },
      { name = "DAG_BUCKET", value = var.dag_bucket_name },
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = aws_cloudwatch_log_group.airflow.name
        "awslogs-region"        = "us-east-1"
        "awslogs-stream-prefix" = "web"
      }
    }
  }])

  tags = var.tags
}

resource "aws_ecs_service" "webserver" {
  name            = "${local.name}-web"
  cluster         = var.cluster_arn
  task_definition = aws_ecs_task_definition.webserver.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = var.subnet_ids
    security_groups = [var.security_group_id]
  }
}
