# tf lock table moved to bootstrap/ - used to live in state.tf here, but it
# can't be in the same state it locks, so it got pulled out
locals {
  prefix = "dataplatform-${var.environment}"
  buckets = {
    raw       = "${local.prefix}-raw"
    processed = "${local.prefix}-processed"
    airflow   = "${local.prefix}-airflow-logs"
  }
}

resource "aws_s3_bucket" "this" {
  for_each = local.buckets
  bucket   = each.value
  tags     = merge(var.tags, { role = each.key })
}

resource "aws_s3_bucket_versioning" "this" {
  for_each = aws_s3_bucket.this
  bucket   = each.value.id
  versioning_configuration {
    status = var.environment == "prod" ? "Enabled" : "Suspended"
  }
}

# raw lands hot, ages to glacier, then expires. processed/logs just expire.
resource "aws_s3_bucket_lifecycle_configuration" "raw" {
  bucket = aws_s3_bucket.this["raw"].id

  rule {
    id     = "archive-then-expire"
    status = "Enabled"

    transition {
      days          = 90
      storage_class = "GLACIER"
    }
    expiration {
      days = 365
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "logs" {
  bucket = aws_s3_bucket.this["airflow"].id

  rule {
    id     = "expire-logs"
    status = "Enabled"
    expiration {
      days = 30
    }
  }
}
