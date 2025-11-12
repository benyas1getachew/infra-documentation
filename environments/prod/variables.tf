variable "db_password" {
  type      = string
  sensitive = true
  # no default in prod - must come from a secret
}
