# grafana dashboards live in ssm so a provisioning sidecar can pull them on boot.
# json moved to dashboards/*.json - templatefile fills in env + cluster name.

resource "aws_ssm_parameter" "platform_dashboard" {
  name  = "/dataplatform/${var.environment}/grafana/dashboards/platform"
  type  = "String"
  tier  = "Advanced" # dashboards blow past the 4kb standard-tier limit
  value = templatefile("${path.module}/dashboards/platform.json", { env = var.environment, cluster = local.name })
  tags  = var.tags
}

resource "aws_ssm_parameter" "pipeline_dashboard" {
  name  = "/dataplatform/${var.environment}/grafana/dashboards/pipeline"
  type  = "String"
  tier  = "Advanced"
  value = templatefile("${path.module}/dashboards/pipeline.json", { cluster = local.name })
  tags  = var.tags
}

resource "aws_ssm_parameter" "streaming_dashboard" {
  name  = "/dataplatform/${var.environment}/grafana/dashboards/streaming"
  type  = "String"
  tier  = "Advanced"
  value = templatefile("${path.module}/dashboards/streaming.json", {})
  tags  = var.tags
}

resource "aws_ssm_parameter" "infra_dashboard" {
  name  = "/dataplatform/${var.environment}/grafana/dashboards/infra"
  type  = "String"
  tier  = "Advanced"
  value = templatefile("${path.module}/dashboards/infra.json", { cluster = local.name })
  tags  = var.tags
}

# no templating in this one, billing metrics aren't per-cluster
resource "aws_ssm_parameter" "cost_dashboard" {
  name  = "/dataplatform/${var.environment}/grafana/dashboards/cost"
  type  = "String"
  tier  = "Advanced"
  value = file("${path.module}/dashboards/cost.json")
  tags  = var.tags
}
