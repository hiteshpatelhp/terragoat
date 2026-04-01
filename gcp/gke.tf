# VULN: GKE cluster with many insecure defaults
resource "google_container_cluster" "insecure" {
  name     = "terragoat-gke"
  location = var.region

  # VULN: basic auth enabled (CKV_GCP_24)
  master_auth {
    username = "admin"
    password = "Admin1234!"

    client_certificate_config {
      issue_client_certificate = true
    }
  }

  # VULN: network policy disabled (CKV_GCP_7)
  network_policy {
    enabled = false
  }

  # VULN: legacy metadata API enabled (CKV_GCP_67)
  # VULN: shielded nodes disabled (CKV_GCP_68)
  # VULN: binary authorization disabled (CKV_GCP_66)

  # VULN: no private cluster (CKV_GCP_25)
  private_cluster_config {
    enable_private_nodes    = false
    enable_private_endpoint = false
  }

  # VULN: dashboard enabled (CKV_GCP_8)
  addons_config {
    kubernetes_dashboard {
      disabled = false
    }
    network_policy_config {
      disabled = true
    }
  }

  # VULN: logging and monitoring disabled (CKV_GCP_67)
  logging_service    = "none"
  monitoring_service = "none"

  # VULN: node pool with default service account (CKV_GCP_69)
  node_config {
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
    # VULN: auto repair and auto upgrade disabled (CKV_GCP_9 / CKV_GCP_10)
    metadata = {
      disable-legacy-endpoints = "false"
    }
  }
}
