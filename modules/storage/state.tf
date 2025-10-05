# dynamodb table terraform uses to lock remote state. lives here because it's
# storage-ish, even though it's a bit of a chicken-and-egg with the backend.
resource "aws_dynamodb_table" "tf_lock" {
  name         = "${local.prefix}-tf-lock"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = var.tags
}
