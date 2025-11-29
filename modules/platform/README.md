# platform

Umbrella module. Wires the others together - networking outputs feed compute,
database, streaming and monitoring - so an environment only instantiates this one with
its sizing.

## inputs

| name | type | default | notes |
|------|------|---------|-------|
| `environment` | string | - | |
| `vpc_cidr` | string | `10.0.0.0/16` | |
| `azs` | list(string) | - | |
| `enable_nat_gateway` | bool | `true` | |
| `services` | map(object) | `{}` | passed through to compute |
| `db_instance_class` | string | `db.t3.micro` | |
| `db_password` | string (sensitive) | - | from `TF_VAR_db_password` |
| `kafka_broker_count` | number | `2` | |
| `tags` | map(string) | `{}` | |

## outputs

`vpc_id`, `alb_dns_name`, `kafka_bootstrap`, `db_endpoint`, `buckets`.

See `environments/dev` and `environments/prod` for how the two are sized differently
off the same module.
