# remote state in s3, locking via dynamodb. the bucket + lock table get
# bootstrapped on a first local apply, then `terraform init -migrate-state`
# moves state here. lock table name matches the one storage module makes.
terraform {
  backend "s3" {
    bucket         = "dataplatform-dev-tfstate"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "dataplatform-dev-tf-lock"
    encrypt        = true
  }
}
