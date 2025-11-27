# 1. localstack for local testing

status: accepted

## context

I wanted to be able to develop and test the terraform without spinning up real AWS
and getting billed for a NAT gateway and an RDS instance every time I `apply`. The
plan/validate loop is cheap, but anything that needs a real resource to exist (state
locking, an ECR push, an actual bucket) isn't.

## decision

Run everything against LocalStack for local work. The aws provider takes a
`localstack` toggle (`environments/*/providers.tf`) that points every service
endpoint at `http://localhost:4566` and skips credential validation. Dev defaults to
localstack on, prod defaults off.

## consequences

- the whole stack comes up locally for $0, which is the point.
- localstack doesn't emulate everything - MWAA was a dead end (see how airflow ended
  up on ECS), and MSK / some IAM edge cases are partial. So "passes against
  localstack" is not the same as "works on real aws". It's a fast first check, not a
  guarantee.
- `scripts/check_localstack.py` is a smoke test that the endpoints are reachable.
