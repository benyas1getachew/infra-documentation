"""quick smoke test that a terraform apply against localstack actually created things.
run after `terraform apply` in environments/dev. not a real test suite, just a sanity poke."""

import sys
import boto3
import logging

logging.basicConfig(level=logging.INFO)
log = logging.getLogger(__name__)

ENDPOINT = "http://localhost:4566"


def client(svc):
    return boto3.client(
        svc,
        endpoint_url=ENDPOINT,
        region_name="us-east-1",
        aws_access_key_id="test",
        aws_secret_access_key="test",
    )


def check_vpc():
    ec2 = client("ec2")
    vpcs = ec2.describe_vpcs()["Vpcs"]
    # print(vpcs)
    non_default = [v for v in vpcs if not v.get("IsDefault")]
    log.info("found %d non-default vpc(s)", len(non_default))
    if not non_default:
        log.error("no vpc - did terraform apply run?")
        return False

    subnets = ec2.describe_subnets()["Subnets"]
    log.info("found %d subnets", len(subnets))
    return len(subnets) >= 2


def check_compute():
    clusters = client("ecs").list_clusters()["clusterArns"]
    log.info("ecs clusters: %s", clusters)
    return bool(clusters)


def check_storage():
    buckets = [b["Name"] for b in client("s3").list_buckets()["Buckets"]]
    log.info("buckets: %s", buckets)
    # raw/processed/airflow-logs should all be there
    return sum("dataplatform" in b for b in buckets) >= 3


CHECKS = {
    "networking": check_vpc,
    "compute": check_compute,
    "storage": check_storage,
}


def main():
    results = {}
    for name, fn in CHECKS.items():
        try:
            results[name] = fn()
        except Exception as e:
            log.error("%s check blew up: %s", name, e)
            results[name] = False

    for name, ok in results.items():
        print(f"{'OK ' if ok else 'FAIL'} {name}")
    return all(results.values())


if __name__ == "__main__":
    sys.exit(0 if main() else 1)
