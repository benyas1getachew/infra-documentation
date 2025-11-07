variable "environment" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "cluster_arn" {
  type = string
}

variable "ecs_cluster_name" {
  type = string
}

variable "kafka_cluster_name" {
  type    = string
  default = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
