# storage

S3 data lake (raw / processed / airflow-logs buckets, versioned, with lifecycle
rules) plus the ECR repos for the container images. Buckets are named
`dataplatform-<env>-<purpose>`.

The terraform state lock table used to live here too - it moved to `bootstrap/`
because it can't sit in the state it locks.
