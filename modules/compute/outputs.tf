output "cluster_arn" {
  value = aws_ecs_cluster.this.arn
}

output "cluster_name" {
  value = aws_ecs_cluster.this.name
}

output "execution_role_arn" {
  value = aws_iam_role.task_execution.arn
}

output "alb_dns_name" {
  value = aws_lb.this.dns_name
}

output "task_role_arn" {
  value = aws_iam_role.task.arn
}
