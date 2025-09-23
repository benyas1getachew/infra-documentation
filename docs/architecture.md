# platform architecture

Notes to self before I start writing terraform. The platform has four moving parts:
ingestion, processing, storage, serving - plus monitoring wrapped around all of it.

## high level

```mermaid
flowchart LR
    src[source systems] --> ing[ingestion / airflow]
    ing --> stream[kafka]
    stream --> proc[stream processors on ecs]
    ing --> lake[(s3 data lake)]
    proc --> lake
    lake --> wh[(rds postgres)]
    wh --> api[serving api]
    wh --> dash[grafana]

    subgraph monitoring
        cw[cloudwatch] --> sns[sns alerts]
        prom[prometheus] --> dash
    end
```

## network

Everything sits in one VPC. Public subnets hold the load balancer and NAT; private
subnets hold ECS tasks, Kafka, and the database. Nothing data-bearing gets a public IP.

```mermaid
flowchart TB
    igw[internet gateway] --> pub
    subgraph pub[public subnets - 2 az]
        alb[alb]
        nat[nat gateway]
    end
    nat --> priv
    subgraph priv[private subnets - 2 az]
        ecs[ecs tasks]
        kafka[kafka brokers]
        rds[(rds)]
    end
```

## dev vs prod

Dev runs single-AZ with no NAT gateway to keep it nearly free. Prod is multi-AZ with
NAT, backups, and autoscaling. Same modules, different variables - that's the whole point.
