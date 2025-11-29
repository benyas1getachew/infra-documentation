# compute

ECS Fargate cluster, an ALB out front, and the IAM roles the tasks run with. Services
are driven by the `services` map - each entry becomes a task definition + service +
target group + listener rule. Autoscaling (CPU target tracking) is prod-only.

## inputs

| name | type | default | notes |
|------|------|---------|-------|
| `environment` | string | - | gates autoscaling |
| `vpc_id` | string | - | |
| `private_subnet_ids` | list(string) | - | tasks run here |
| `public_subnet_ids` | list(string) | - | alb lives here |
| `data_bucket_arn` | string | `""` | granted to the task role for read/write |
| `services` | map(object) | `{}` | name -> {image, container_port, cpu, memory, desired_count} |
| `tags` | map(string) | `{}` | |

## outputs

`cluster_arn`, `cluster_name`, `alb_dns_name`, `task_role_arn`, `execution_role_arn`.

The task role gets `s3:GetObject/PutObject/DeleteObject/ListBucket` on the data bucket
- the write actions were missing at first and the stream processor couldn't land
output.
