output "bucket_names" {
  value = { for k, b in aws_s3_bucket.this : k => b.id }
}

output "data_bucket_arn" {
  value = aws_s3_bucket.this["processed"].arn
}

output "raw_bucket_arn" {
  value = aws_s3_bucket.this["raw"].arn
}
