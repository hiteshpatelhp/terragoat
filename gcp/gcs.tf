# VULN: GCS bucket publicly accessible (CKV_GCP_28)
resource "google_storage_bucket" "public" {
  name     = "terragoat-public-bucket"
  location = "US"

  # VULN: uniform bucket-level access disabled (CKV_GCP_29)
  uniform_bucket_level_access = false

  # VULN: versioning disabled (CKV_GCP_29)
  versioning {
    enabled = false
  }
}

# VULN: allUsers can read the bucket
resource "google_storage_bucket_iam_member" "public_read" {
  bucket = google_storage_bucket.public.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

# VULN: no retention policy, no logging (CKV_GCP_62)
resource "google_storage_bucket" "no_logging" {
  name     = "terragoat-no-logging"
  location = "US"
}
