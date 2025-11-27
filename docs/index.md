# data platform infra

Terraform for a full data platform - Airflow ingestion, Kafka streaming, an S3 data
lake + RDS, and Grafana/Prometheus monitoring, all behind one VPC.

Start with [architecture](architecture.md) for the shape of it, [runbook](runbook.md)
for how to stand it up and operate it, and the decision records for why things are the
way they are (the streaming layer used to be Kinesis - see
[kafka over kinesis](adr/0002-kafka-over-kinesis.md)).

Local development runs against LocalStack so none of this needs a real AWS account to
explore.
