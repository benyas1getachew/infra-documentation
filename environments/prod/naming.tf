locals {
  name_prefix = "dataplatform-prod"

  common_tags = {
    project     = "data-platform"
    environment = "prod"
    managed_by  = "terraform"
    owner       = "data-eng"
    cost_center = "data-eng"
  }
}
