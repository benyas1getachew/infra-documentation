# networking

VPC and everything around it - public/private subnets across the given AZs, an
internet gateway, an optional NAT gateway, route tables, and the per-service security
groups (airflow, kafka, redis, postgres). Data-bearing things live in private subnets
with no public IP.

## inputs

| name | type | default | notes |
|------|------|---------|-------|
| `environment` | string | - | dev or prod |
| `vpc_cidr` | string | `10.0.0.0/16` | subnets are carved out of this |
| `azs` | list(string) | `["us-east-1a","us-east-1b"]` | one public + one private subnet per az |
| `enable_nat_gateway` | bool | `true` | off in dev to skip the NAT hourly cost |
| `tags` | map(string) | `{}` | merged onto everything |

## outputs

| name | notes |
|------|-------|
| `vpc_id` | |
| `public_subnet_ids` / `private_subnet_ids` | lists, ordered by az |
| `security_group_ids` | map of service name -> sg id |
| `vpc_cidr` | echoed back for downstream rules |

## notes

Private subnet CIDRs are offset past the public ones with `cidrsubnet(..., i +
length(azs))` - an earlier version overlapped them, which is the kind of thing plan
doesn't catch but apply does.
