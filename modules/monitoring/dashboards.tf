# grafana dashboards live in ssm so a provisioning sidecar can pull them on boot.
# the json is inline here for now - gets unwieldy fast, see how big this file is.

locals {
  platform_dashboard = jsonencode({
    title         = "platform overview"
    schemaVersion = 39
    timezone      = "browser"
    time          = { from = "now-6h", to = "now" }
    templating = {
      list = [{
        name    = "env"
        type    = "constant"
        query   = var.environment
        current = { text = var.environment, value = var.environment }
      }]
    }
    panels = [
      {
        id    = 1
        title = "running ecs tasks"
        type  = "timeseries"
        gridPos = { h = 8, w = 12, x = 0, y = 0 }
        targets = [{
          namespace  = "AWS/ECS"
          metricName = "TaskCount"
          statistic  = "Average"
          dimensions = { ClusterName = "${local.name}" }
        }]
      },
      {
        id    = 2
        title = "alb 5xx"
        type  = "timeseries"
        gridPos = { h = 8, w = 12, x = 12, y = 0 }
        targets = [{
          namespace  = "AWS/ApplicationELB"
          metricName = "HTTPCode_Target_5XX_Count"
          statistic  = "Sum"
        }]
      },
      {
        id    = 3
        title = "rds cpu"
        type  = "gauge"
        gridPos = { h = 8, w = 6, x = 0, y = 8 }
        targets = [{
          namespace  = "AWS/RDS"
          metricName = "CPUUtilization"
          statistic  = "Average"
        }]
      },
    ]
  })

  pipeline_dashboard = jsonencode({
    title         = "pipeline health"
    schemaVersion = 39
    timezone      = "browser"
    time          = { from = "now-24h", to = "now" }
    panels = [
      {
        id    = 1
        title = "airflow task failures"
        type  = "stat"
        gridPos = { h = 6, w = 8, x = 0, y = 0 }
        targets = [{
          namespace  = "AWS/ECS"
          metricName = "TaskCount"
          statistic  = "Minimum"
          dimensions = { ClusterName = "${local.name}", ServiceName = "${local.name}-airflow" }
        }]
      },
      {
        id    = 2
        title = "kafka consumer lag"
        type  = "timeseries"
        gridPos = { h = 8, w = 16, x = 8, y = 0 }
        targets = [{
          namespace  = "AWS/Kafka"
          metricName = "MaxOffsetLag"
          statistic  = "Maximum"
        }]
      },
    ]
  })
}

resource "aws_ssm_parameter" "platform_dashboard" {
  name = "/dataplatform/${var.environment}/grafana/dashboards/platform"
  type = "String"
  tier = "Advanced" # dashboards blow past the 4kb standard-tier limit
  value = local.platform_dashboard
  tags  = var.tags
}

resource "aws_ssm_parameter" "pipeline_dashboard" {
  name  = "/dataplatform/${var.environment}/grafana/dashboards/pipeline"
  type  = "String"
  tier  = "Advanced"
  value = local.pipeline_dashboard
  tags  = var.tags
}
