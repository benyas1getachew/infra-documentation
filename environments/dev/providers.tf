variable "localstack" {
  type    = bool
  default = true
}

provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  s3_use_path_style           = var.localstack
  skip_credentials_validation = var.localstack
  skip_metadata_api_check     = var.localstack
  skip_requesting_account_id   = var.localstack

  dynamic "endpoints" {
    for_each = var.localstack ? [1] : []
    content {
      ec2        = "http://localhost:4566"
      ecs        = "http://localhost:4566"
      s3         = "http://localhost:4566"
      dynamodb   = "http://localhost:4566"
      ecr        = "http://localhost:4566"
      rds        = "http://localhost:4566"
      iam        = "http://localhost:4566"
      cloudwatch = "http://localhost:4566"
      logs       = "http://localhost:4566"
      sns        = "http://localhost:4566"
      kafka      = "http://localhost:4566"
      elbv2      = "http://localhost:4566"
      sts        = "http://localhost:4566"
    }
  }
}
