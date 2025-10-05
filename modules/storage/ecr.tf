variable "ecr_repos" {
  description = "container image repos to create"
  type        = list(string)
  default     = ["airflow", "stream-processor", "api"]
}

resource "aws_ecr_repository" "this" {
  for_each = toset(var.ecr_repos)
  name     = "${local.prefix}/${each.value}"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = var.tags
}

resource "aws_ecr_lifecycle_policy" "this" {
  for_each   = aws_ecr_repository.this
  repository = each.value.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "keep last 10 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 10
      }
      action = { type = "expire" }
    }]
  })
}
