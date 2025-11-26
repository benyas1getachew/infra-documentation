# cost notes

No fixed dollar figures here on purpose - the real number depends on region, how
long things run, and data transfer. Infracost runs on every PR (`infracost.yml`)
and comments the actual breakdown for the prod config. Run it locally with:

```
infracost breakdown --path environments/prod
```

## what actually drives the bill

**dev** is built to be nearly free:
- single AZ, `enable_nat_gateway = false` - NAT gateways are the sneaky-expensive
  line item, so dev skips it
- `db.t3.micro` RDS, 2x `kafka.t3.small` brokers
- most of it can run on LocalStack, so day-to-day dev is $0

**prod** is where money goes, roughly in this order:
- NAT gateway (hourly + per-GB) and the RDS instance (`db.r6g.large`, multi-AZ
  doubles it)
- MSK - 3 brokers running 24/7
- ECS Fargate tasks (api + stream-processor + grafana + prometheus) and the ALB
- S3 + data transfer, which is usage-dependent and hard to predict up front

## guardrails

- `monthly_budget_usd` (default 200) sets an AWS Budget per env; alerts fire at
  80% actual and 100% forecasted to the alerts SNS topic
- S3 lifecycle rules expire raw data so the data lake doesn't grow forever
- dev should be torn down when not in use - nothing in it is stateful enough to
  keep paying for
