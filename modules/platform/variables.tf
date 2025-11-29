variable "environment" {
  type = string
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "azs" {
  type = list(string)
}

variable "enable_nat_gateway" {
  type    = bool
  default = true
}

variable "services" {
  type = map(object({
    image          = string
    container_port = number
    cpu            = number
    memory         = number
    desired_count  = number
  }))
  default = {}
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "db_password" {
  description = "rds master password, comes from TF_VAR_db_password"
  type        = string
  sensitive   = true
}

variable "kafka_broker_count" {
  type    = number
  default = 2
}

variable "tags" {
  type    = map(string)
  default = {}
}
