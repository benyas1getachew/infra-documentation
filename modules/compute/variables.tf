variable "environment" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "data_bucket_arn" {
  description = "data lake bucket the tasks read/write"
  type        = string
  default     = ""
}

# map of service name -> container settings
variable "services" {
  type = map(object({
    image         = string
    container_port = number
    cpu           = number
    memory        = number
    desired_count = number
  }))
  default = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}
