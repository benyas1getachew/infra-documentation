# infra-documentation

Terraform IaC for a full data platform - ingestion (Airflow), streaming (Kafka),
storage (S3 data lake + RDS), and monitoring (Grafana/Prometheus). Tested locally
against LocalStack so the whole thing runs without a real AWS bill.

Companion to the ML-platform infra repo: that one covers training/serving, this one
covers the data side.

## layout

```
modules/        reusable terraform modules (networking, compute, storage, ...)
environments/   dev + prod, each calling the modules with its own sizing
```

Still building this out.
