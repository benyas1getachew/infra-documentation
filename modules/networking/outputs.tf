output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "security_group_ids" {
  description = "service name -> sg id"
  value = {
    airflow  = aws_security_group.airflow.id
    kafka    = aws_security_group.kafka.id
    redis    = aws_security_group.redis.id
    postgres = aws_security_group.postgres.id
  }
}

output "vpc_cidr" {
  value = aws_vpc.this.cidr_block
}
