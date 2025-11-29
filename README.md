# infra-documentation

Terraform IaC for a full data platform - ingestion (Airflow), streaming (Kafka),
storage (S3 data lake + RDS), and monitoring (Grafana/Prometheus). Tested locally
against LocalStack so the whole thing runs without a real AWS bill.

Companion to the ML-platform infra repo: that one covers training/serving, this one
covers the data side.

## layout

```
bootstrap/      state bucket + lock table - run once per env before anything else
modules/        reusable terraform modules (networking, compute, storage, ...)
environments/   dev + prod, each calling the modules with its own sizing
docs/           architecture, adrs, runbook, cost notes
.github/        plan-on-pr, apply, infracost, drift workflows
```

## quickstart

State lives in S3 with DynamoDB locking, so it's two phases - bootstrap the state
infra first, then the env. (see `docs/runbook.md` for the why.)

```
# 1. state bucket + lock table (local state, once per env)
cd bootstrap
terraform init
terraform apply -var environment=dev

# 2. the env itself
cd ../environments/dev
terraform init
terraform apply
```

### local / localstack

To poke at it without real AWS, bring up LocalStack and flip the toggle:

```
docker compose -f docker-compose.localstack.yml up -d
python scripts/check_localstack.py     # smoke-test the endpoints
```

Dev defaults to `localstack = true`; prod talks to real AWS.

## ci

Every PR runs fmt -> validate -> plan and posts the plan as a comment. Merging to main
applies dev; prod is a manual dispatch gated on a reviewer. There's also Infracost on
PRs and a weekly drift check.

```mermaid
flowchart LR
    pr[open pr] --> checks[fmt + validate + plan]
    checks --> comment["plan posted as PR comment (truncated >64k handled)"]
    checks --> guard{plan destroys?}
    guard -->|yes| block[blocked unless allow-destroy label]
    guard -->|no| merge[merge to main]
    merge --> dev[apply dev]
    dev --> prod[manual dispatch then apply prod]
```

## docs

Architecture diagrams, ADRs, the runbook and cost notes live under `docs/` and build
as an MkDocs site - `pip install -r requirements-docs.txt && mkdocs serve`.
