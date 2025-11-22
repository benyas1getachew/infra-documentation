# run this once per environment with local state, BEFORE the env's s3 backend
# exists - it creates the bucket + lock table that backend then points at.
# resolves the chicken-and-egg: state infra can't store its own state remotely.

locals {
  prefix = "dataplatform-${var.environment}"
}

resource "aws_s3_bucket" "tfstate" {
  bucket = "${local.prefix}-tfstate"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_dynamodb_table" "tf_lock" {
  name         = "${local.prefix}-tf-lock"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}
