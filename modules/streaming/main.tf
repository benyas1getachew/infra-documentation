# first pass: kinesis. simpler to stand up than msk and localstack supports it.
# not totally sure this is the right call - the rest of the platform assumes kafka
# topics, so consumers would need rewriting. revisit.

locals {
  name = "dataplatform-${var.environment}"
}

resource "aws_kinesis_stream" "events" {
  name             = "${local.name}-events"
  shard_count      = var.shard_count
  retention_period = 24

  stream_mode_details {
    stream_mode = "PROVISIONED"
  }

  tags = var.tags
}
