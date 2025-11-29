# monitoring

CloudWatch alarms (pipeline failure, consumer lag, high CPU) wired to an SNS topic,
Grafana + Prometheus running on ECS, the Grafana dashboards (stored in SSM as JSON),
and an AWS Budget for cost alerts.

## inputs

| name | type | default | notes |
|------|------|---------|-------|
| `environment` | string | - | |
| `vpc_id` | string | - | |
| `subnet_ids` | list(string) | - | grafana/prometheus tasks |
| `cluster_arn` | string | - | ecs cluster to run on |
| `ecs_cluster_name` | string | - | used in alarm dimensions |
| `kafka_cluster_name` | string | `""` | lag alarm dimension |
| `monthly_budget_usd` | number | `200` | budget alert threshold |
| `tags` | map(string) | `{}` | |

No outputs module - this is a leaf, nothing downstream reads from it.

## notes

Grafana and Prometheus don't have a task execution role yet, so the CloudWatch-logs
path for those two containers is incomplete. Prometheus runs the stock image, which
only self-scrapes until a real scrape config goes in (there's a TODO on it). The two
SGs reference each other through standalone `aws_security_group_rule` resources rather
than inline rules - inline rules deadlocked on a circular dependency.
