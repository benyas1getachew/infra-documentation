terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
  }

  # local on purpose - this is what bootstraps the remote backend
  backend "local" {}
}

provider "aws" {
  region = var.aws_region
}
