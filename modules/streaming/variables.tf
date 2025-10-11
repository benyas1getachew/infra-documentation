variable "environment" {
  type = string
}

variable "shard_count" {
  type    = number
  default = 1
}

variable "tags" {
  type    = map(string)
  default = {}
}
