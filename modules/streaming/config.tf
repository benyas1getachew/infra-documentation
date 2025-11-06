resource "aws_msk_configuration" "this" {
  name           = "${local.name}-kafka-cfg"
  kafka_versions = ["3.6.0"]

  server_properties = <<-EOT
    auto.create.topics.enable=true
    default.replication.factor=${var.broker_count}
    min.insync.replicas=1
    num.partitions=3
  EOT
}

# topics the platform expects. msk doesn't manage topics in terraform, so this is
# just documentation of what the producers create on first publish.
locals {
  topics = ["raw-events", "enriched-events", "dlq"]
}
