variable "environment" {
  description = "dev or prod"
  type        = string
}

variable "vpc_cidr" {
  description = "cidr block subnets get carved out of"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "availability zones to spread subnets across"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

# turning this off in dev saves the NAT gateway hourly cost
variable "enable_nat_gateway" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
