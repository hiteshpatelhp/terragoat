# VULN: S3 bucket with ACL public-read (CKV_AWS_20)
resource "aws_s3_bucket" "public_bucket" {
  bucket = "${var.bucket_prefix}-public"

  tags = {
    Name        = "public-bucket"
    Environment = var.environment
  }
}

resource "aws_s3_bucket_acl" "public_bucket_acl" {
  bucket = aws_s3_bucket.public_bucket.id
  # VULN: public-read ACL
  acl    = "public-read"
}

# VULN: no versioning enabled (CKV_AWS_21)
resource "aws_s3_bucket" "unversioned_bucket" {
  bucket = "${var.bucket_prefix}-unversioned"
}

# VULN: no server-side encryption (CKV_AWS_19)
resource "aws_s3_bucket" "unencrypted_bucket" {
  bucket = "${var.bucket_prefix}-unencrypted"
}

# VULN: public access block not set (CKV_AWS_53 / CKV2_AWS_6)
resource "aws_s3_bucket" "no_public_block" {
  bucket = "${var.bucket_prefix}-no-block"
}

# VULN: all four public_access_block settings disabled
resource "aws_s3_bucket_public_access_block" "disabled" {
  bucket = aws_s3_bucket.no_public_block.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# VULN: no MFA delete, no versioning (CKV_AWS_21)
resource "aws_s3_bucket_versioning" "no_mfa_delete" {
  bucket = aws_s3_bucket.unversioned_bucket.id
  versioning_configuration {
    status     = "Disabled"
    mfa_delete = "Disabled"
  }
}

# VULN: logging not enabled on any of the above buckets (CKV_AWS_18)
# (no aws_s3_bucket_logging resource attached)
