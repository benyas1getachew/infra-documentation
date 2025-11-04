# where i left off

Picking this back up after a few weeks heads-down on the rag project. Notes to self
so i don't have to re-read every module:

done:
- networking (vpc, subnets, gateways, routes, sgs) - looks solid
- compute (ecs, alb, autoscaling, iam)
- storage (s3 + lifecycle, dynamodb lock, ecr)
- database (rds postgres)
- airflow on ecs (gave up on mwaa, localstack can't do it)

half done / broken:
- streaming - went with kinesis but it doesn't fit. the whole platform talks kafka.
  the consumer service is stubbed and commented out. rip kinesis out, do msk.

not started:
- monitoring module (cloudwatch alarms, sns, grafana/prometheus)
- environments (dev/prod)
- ci/cd
- docs

plan: finish streaming first since it's the thing that's actually broken.
