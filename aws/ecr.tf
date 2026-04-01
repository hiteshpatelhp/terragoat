# VULN: ECR repository with mutable image tags (CKV_AWS_51)
resource "aws_ecr_repository" "mutable" {
  name                 = "terragoat-mutable"
  image_tag_mutability = "MUTABLE"

  # VULN: image scanning disabled (CKV_AWS_163)
  image_scanning_configuration {
    scan_on_push = false
  }

  # VULN: no encryption config (CKV_AWS_136)
  # encryption_configuration { ... }
}

# VULN: ECR lifecycle policy allows many untagged images to pile up
resource "aws_ecr_lifecycle_policy" "no_cleanup" {
  repository = aws_ecr_repository.mutable.name

  policy = jsonencode({
    rules = []
  })
}

# VULN: public ECR repository (CKV_AWS_51)
resource "aws_ecrpublic_repository" "public_repo" {
  repository_name = "terragoat-public"
}
