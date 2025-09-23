# aws provider pointed at localstack for local dev.
# real deploys override these via -var or a tfvars without the endpoints block.

variable "localstack" {
  description = "route aws calls to localstack instead of real aws"
  type        = bool
  default     = true
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

provider "aws" {
  region                      = var.aws_region
  access_key                  = "test"
  secret_key                  = "test"
  s3_use_path_style           = var.localstack
  skip_credentials_validation = var.localstack
  skip_metadata_api_check     = var.localstack
  skip_requesting_account_id   = var.localstack

  dynamic "endpoints" {
    for_each = var.localstack ? [1] : []
    content {
      ec2            = "http://localhost:4566"
      ecs            = "http://localhost:4566"
      s3             = "http://localhost:4566"
      dynamodb       = "http://localhost:4566"
      ecr            = "http://localhost:4566"
      rds            = "http://localhost:4566"
      iam            = "http://localhost:4566"
      cloudwatch     = "http://localhost:4566"
      logs           = "http://localhost:4566"
      sns            = "http://localhost:4566"
      kafka          = "http://localhost:4566"
      kinesis        = "http://localhost:4566"
      elbv2          = "http://localhost:4566"
      sts            = "http://localhost:4566"
      ssm            = "http://localhost:4566"
    }
  }
}
