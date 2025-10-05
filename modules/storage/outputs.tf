output "bucket_names" {
  value = { for k, b in aws_s3_bucket.this : k => b.id }
}

output "data_bucket_arn" {
  value = aws_s3_bucket.this["processed"].arn
}

output "raw_bucket_arn" {
  value = aws_s3_bucket.this["raw"].arn
}

output "lock_table_name" {
  value = aws_dynamodb_table.tf_lock.name
}

output "ecr_repo_urls" {
  value = { for k, r in aws_ecr_repository.this : k => r.repository_url }
}
