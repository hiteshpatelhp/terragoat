variable "role_name" {}

# VULN: reusable module that creates overly permissive IAM role
resource "aws_iam_role" "this" {
  name = var.role_name

  # VULN: any AWS principal can assume this role
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = "*" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "this" {
  role = aws_iam_role.this.id

  # VULN: wildcard on all actions and resources
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "*"
      Resource = "*"
    }]
  })
}

output "role_arn" {
  value = aws_iam_role.this.arn
}
