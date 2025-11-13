locals {
  name_prefix = "dataplatform-dev"

  common_tags = {
    project     = "data-platform"
    environment = "dev"
    managed_by  = "terraform"
    owner       = "data-eng"
  }
}
