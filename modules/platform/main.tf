# umbrella module - wires the child modules together so each environment just
# calls this one with its own sizing. networking outputs feed everything else.

module "networking" {
  source = "../networking"

  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  azs                = var.azs
  enable_nat_gateway = var.enable_nat_gateway
  tags               = var.tags
}

module "storage" {
  source = "../storage"

  environment = var.environment
  tags        = var.tags
}

module "compute" {
  source = "../compute"

  environment        = var.environment
  vpc_id             = module.networking.vpc_id
  private_subnet_ids = module.networking.private_subnet_ids
  public_subnet_ids  = module.networking.public_subnet_ids
  data_bucket_arn    = module.storage.data_bucket_arn
  services           = var.services
  tags               = var.tags
}

module "database" {
  source = "../database"

  environment       = var.environment
  subnet_ids        = module.networking.private_subnet_ids
  security_group_id = module.networking.security_group_ids["postgres"]
  instance_class    = var.db_instance_class
  db_password       = var.db_password
  tags              = var.tags
}

module "airflow" {
  source = "../airflow"

  environment        = var.environment
  cluster_arn        = module.compute.cluster_arn
  subnet_ids         = module.networking.private_subnet_ids
  security_group_id  = module.networking.security_group_ids["airflow"]
  execution_role_arn = module.compute.execution_role_arn
  dag_bucket_name    = module.storage.bucket_names["airflow"]
  tags               = var.tags
}

module "streaming" {
  source = "../streaming"

  environment       = var.environment
  subnet_ids        = module.networking.private_subnet_ids
  security_group_id = module.networking.security_group_ids["kafka"]
  cluster_arn       = module.compute.cluster_arn
  broker_count      = var.kafka_broker_count
  tags              = var.tags
}

module "monitoring" {
  source = "../monitoring"

  environment        = var.environment
  vpc_id             = module.networking.vpc_id
  subnet_ids         = module.networking.private_subnet_ids
  cluster_arn        = module.compute.cluster_arn
  ecs_cluster_name   = module.compute.cluster_name
  kafka_cluster_name = "dataplatform-${var.environment}-kafka"
  tags               = var.tags
}
