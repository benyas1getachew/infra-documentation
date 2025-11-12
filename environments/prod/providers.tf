# prod talks to real aws by default. flip localstack=true to dry-run locally.
variable "localstack" {
  type    = bool
  default = false
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

provider "aws" {
  region = var.aws_region

  # localstack-only knobs, no-ops against real aws
  access_key                  = var.localstack ? "test" : null
  secret_key                  = var.localstack ? "test" : null
  s3_use_path_style           = var.localstack
  skip_credentials_validation = var.localstack
  skip_metadata_api_check     = var.localstack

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
