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
