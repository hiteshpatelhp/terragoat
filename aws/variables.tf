variable "region" {
  default = "us-east-1"
}

variable "environment" {
  default = "dev"
}

variable "db_password" {
  # VULN: sensitive value with no sensitive = true, and has a default (CKV_TF_1)
  default = "Admin1234!"
}

variable "bucket_prefix" {
  default = "terragoat"
}
