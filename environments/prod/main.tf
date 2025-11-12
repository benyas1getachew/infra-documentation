locals {
  tags = {
    project     = "data-platform"
    environment = "prod"
    managed_by  = "terraform"
    cost_center = "data-eng"
  }
}

module "platform" {
  source = "../../modules/platform"

  environment = "prod"

  azs                = ["us-east-1a", "us-east-1b"]
  enable_nat_gateway = true

  db_instance_class  = "db.r6g.large"
  kafka_broker_count = 3

  services = {
    api = {
      image          = "placeholder/api:latest"
      container_port = 8000
      cpu            = 512
      memory         = 1024
      desired_count  = 3
    }
    stream-processor = {
      image          = "placeholder/stream-processor:latest"
      container_port = 8080
      cpu            = 512
      memory         = 1024
      desired_count  = 2
    }
  }

  db_password = var.db_password
  tags        = local.tags
}
