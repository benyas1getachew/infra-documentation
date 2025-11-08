output "vpc_id" {
  value = module.networking.vpc_id
}

output "alb_dns_name" {
  value = module.compute.alb_dns_name
}

output "kafka_bootstrap" {
  value = module.streaming.bootstrap_brokers
}

output "db_endpoint" {
  value = module.database.endpoint
}

output "buckets" {
  value = module.storage.bucket_names
}
