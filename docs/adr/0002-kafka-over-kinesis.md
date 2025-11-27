# 2. msk kafka over kinesis

status: accepted (replaced an earlier kinesis attempt)

## context

The streaming layer started on Kinesis - it's the path-of-least-resistance AWS
stream and the provider support is simple. I had it half-wired to the VPC before I
stepped away from this project for a few weeks.

When I came back, two things had changed my mind:

- the stream processors and the rest of the platform are Kafka-shaped already
  (consumer groups, topic semantics). Kinesis shards don't map cleanly and I was
  writing glue to pretend they did.
- portability - Kafka runs anywhere, Kinesis is AWS-only. For a portfolio piece that
  matters.

## decision

Rip out Kinesis, use MSK (managed Kafka). The `streaming` module creates the cluster,
a configuration, and the consumer service.

## consequences

- MSK is heavier and slower to stand up than Kinesis, and localstack only partly
  emulates it - so this module is more "validates" than "fully exercised locally".
- worth it for the cleaner consumer model and not being locked to one cloud's stream
  primitive.
