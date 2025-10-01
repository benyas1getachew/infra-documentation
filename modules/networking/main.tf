# vpc + public/private subnets across the configured AZs.
# gateways, routes and security groups come in later.

locals {
  name = "dataplatform-${var.environment}"
  # carve /20s out of the vpc cidr, public first then private.
  # private has to start past the public block or the cidrs collide
  public_cidrs  = [for i, _ in var.azs : cidrsubnet(var.vpc_cidr, 4, i)]
  private_cidrs = [for i, _ in var.azs : cidrsubnet(var.vpc_cidr, 4, i + length(var.azs))]
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.tags, { Name = local.name })
}

resource "aws_subnet" "public" {
  count                   = length(var.azs)
  vpc_id                  = aws_vpc.this.id
  cidr_block              = local.public_cidrs[count.index]
  availability_zone       = var.azs[count.index]
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = "${local.name}-public-${count.index}"
    tier = "public"
  })
}

resource "aws_subnet" "private" {
  count             = length(var.azs)
  vpc_id            = aws_vpc.this.id
  cidr_block        = local.private_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = merge(var.tags, {
    Name = "${local.name}-private-${count.index}"
    tier = "private"
  })
}
