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


if __name__ == "__main__":
    ok = check_vpc()
    sys.exit(0 if ok else 1)
