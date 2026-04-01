variable "bucket_name" {}
variable "environment" { default = "dev" }

# VULN: reusable module that creates insecure S3 buckets
resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name
}

# VULN: ACL public-read-write
resource "aws_s3_bucket_acl" "this" {
  bucket = aws_s3_bucket.this.id
  acl    = "public-read-write"
}

# VULN: no encryption
# VULN: no versioning
# VULN: no logging
# VULN: public access not blocked

output "bucket_id" {
  value = aws_s3_bucket.this.id
}

output "bucket_arn" {
  value = aws_s3_bucket.this.arn
}
