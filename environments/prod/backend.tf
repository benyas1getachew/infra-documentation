terraform {
  backend "s3" {
    bucket         = "dataplatform-prod-tfstate"
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "dataplatform-prod-tf-lock"
    encrypt        = true
  }
}
