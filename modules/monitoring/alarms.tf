locals {
  name = "dataplatform-${var.environment}"
  # TODO point these at the sns topic once it exists
  alarm_actions = []
}

# airflow tasks failing shows up as ecs tasks dying repeatedly. crude but works.
resource "aws_cloudwatch_metric_alarm" "pipeline_failure" {
  alarm_name          = "${local.name}-pipeline-failure"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "TaskCount"
  namespace           = "ECS/ContainerInsights"
  period              = 300
  statistic           = "Minimum"
  threshold           = 0
  alarm_description   = "scheduler/worker tasks dropped to zero"
  treat_missing_data  = "breaching"
  alarm_actions       = local.alarm_actions

  dimensions = {
    ClusterName = var.ecs_cluster_name
  }
}

resource "aws_cloudwatch_metric_alarm" "consumer_lag" {
  alarm_name          = "${local.name}-consumer-lag"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "MaxOffsetLag"
  namespace           = "AWS/Kafka"
  period              = 300
  statistic           = "Maximum"
  threshold           = 10000
  alarm_description   = "kafka consumers falling behind"
  alarm_actions       = local.alarm_actions

  dimensions = {
    "Cluster Name" = var.kafka_cluster_name
  }
}

resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "${local.name}-ecs-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 300
  statistic           = "Average"
  threshold           = 85
  alarm_actions       = local.alarm_actions

  dimensions = {
    ClusterName = var.ecs_cluster_name
  }
}
