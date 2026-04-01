# VULN: S3 bucket for CloudTrail — no MFA delete, no encryption, public
resource "aws_s3_bucket" "cloudtrail_bucket" {
  bucket        = "${var.bucket_prefix}-cloudtrail-logs"
  force_destroy = true
}

resource "aws_s3_bucket_policy" "cloudtrail_bucket_policy" {
  bucket = aws_s3_bucket.cloudtrail_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AWSCloudTrailAclCheck"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = aws_s3_bucket.cloudtrail_bucket.arn
      },
      {
        Sid       = "AWSCloudTrailWrite"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.cloudtrail_bucket.arn}/prefix/AWSLogs/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}

# VULN: CloudTrail — not multi-region (CKV_AWS_36)
# VULN: no log file validation (CKV_AWS_36)
# VULN: no CloudWatch logs integration (CKV_AWS_35)
# VULN: no KMS encryption (CKV_AWS_35)
resource "aws_cloudtrail" "insecure" {
  name                          = "terragoat-trail"
  s3_bucket_name                = aws_s3_bucket.cloudtrail_bucket.id
  include_global_service_events = false

  # VULN: not multi-region
  is_multi_region_trail = false

  # VULN: no log validation
  enable_log_file_validation = false

  # VULN: no CloudWatch logs
  # cloud_watch_logs_group_arn = ...

  # VULN: no KMS key
  # kms_key_id = ...

  event_selector {
    read_write_type           = "WriteOnly"
    include_management_events = false
  }
}
