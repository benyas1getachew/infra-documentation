locals {
  tags = {
    project     = "data-platform"
    environment = "dev"
    managed_by  = "terraform"
  }
}

module "platform" {
  source = "../../modules/platform"

  environment = "dev"

  # single az, no nat - keeps dev close to free
  azs                = ["us-east-1a"]
  enable_nat_gateway = false

  db_instance_class  = "db.t3.micro"
  kafka_broker_count = 2

  services = {
    api = {
      image          = "placeholder/api:latest"
      container_port = 8000
      cpu            = 256
      memory         = 512
      desired_count  = 1
    }
  }

  db_password = var.db_password
  tags        = local.tags
}
