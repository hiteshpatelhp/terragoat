# VULN: IAM policy with wildcard actions and resources (CKV_AWS_1 / CKV_AWS_40)
resource "aws_iam_policy" "admin_wildcard" {
  name        = "terragoat-admin-wildcard"
  description = "Wildcard admin policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "*"
        Resource = "*"
      }
    ]
  })
}

# VULN: IAM role with overly permissive trust (any AWS principal can assume)
resource "aws_iam_role" "overly_permissive" {
  name = "terragoat-overly-permissive"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { AWS = "*" }
        Action    = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "admin_attach" {
  role       = aws_iam_role.overly_permissive.name
  policy_arn = aws_iam_policy.admin_wildcard.arn
}

# VULN: inline policy with wildcard (CKV_AWS_40)
resource "aws_iam_user" "terragoat_user" {
  name = "terragoat-user"
  # VULN: no permissions boundary
}

resource "aws_iam_user_policy" "inline_wildcard" {
  name = "inline-wildcard"
  user = aws_iam_user.terragoat_user.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:*"
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "ec2:*"
        Resource = "*"
      }
    ]
  })
}

# VULN: access keys created for IAM user (CKV_AWS_2)
resource "aws_iam_access_key" "terragoat_key" {
  user = aws_iam_user.terragoat_user.name
}

# VULN: IAM group with admin policy
resource "aws_iam_group" "admins" {
  name = "terragoat-admins"
}

resource "aws_iam_group_policy_attachment" "admin_group_attach" {
  group      = aws_iam_group.admins.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# VULN: password policy not enforced (CKV_AWS_9 through CKV_AWS_16)
resource "aws_iam_account_password_policy" "weak" {
  minimum_password_length        = 6
  require_lowercase_characters   = false
  require_numbers                = false
  require_uppercase_characters   = false
  require_symbols                = false
  allow_users_to_change_password = true
  max_password_age               = 0
  password_reuse_prevention      = 0
}
