resource "aws_ecr_repository" "this" {
  name = var.ecr_name

  image_scanning_configuration { scan_on_push = var.scan_on_push }

  # Easier cleanup for labs; set false in prod
  force_delete = true

  tags = merge(var.tags, { Name = var.ecr_name })
}

# (optional) allow this AWS account full access to the repo
data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

resource "aws_ecr_repository_policy" "policy" {
  repository = aws_ecr_repository.this.name
  policy     = jsonencode({
    Version = "2008-10-17",
    Statement = [{
      Sid: "AllowAccount",
      Effect: "Allow",
      Principal: { AWS: "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root" },
      Action: "ecr:*"
    }]
  })
}