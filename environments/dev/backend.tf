# keeping state local for now. the s3 bucket + dynamodb lock table that
# would hold remote state are created by this same config, so on a clean
# apply there's nothing to point a backend at yet. chicken and egg.
terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}
