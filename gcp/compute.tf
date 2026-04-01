# VULN: GCE instance with public IP and no shielded VM (CKV_GCP_30)
resource "google_compute_instance" "insecure" {
  name         = "terragoat-vm"
  machine_type = "e2-micro"
  zone         = "us-central1-a"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
    # VULN: disk not encrypted with CMEK
  }

  network_interface {
    network = "default"
    # VULN: public IP assigned
    access_config {}
  }

  # VULN: default service account with editor scope (CKV_GCP_30)
  service_account {
    scopes = ["cloud-platform"]
  }

  # VULN: shielded VM disabled (CKV_GCP_39)
  shielded_instance_config {
    enable_secure_boot          = false
    enable_vtpm                 = false
    enable_integrity_monitoring = false
  }

  # VULN: serial port enabled (CKV_GCP_35)
  metadata = {
    serial-port-enable = "true"
    # VULN: OS login disabled (CKV_GCP_32)
    enable-oslogin = "false"
    # VULN: ssh-keys in metadata instead of OS Login
    ssh-keys = "user:ssh-rsa AAAA..."
  }
}

# VULN: firewall rule allows all ingress (CKV_GCP_75)
resource "google_compute_firewall" "allow_all" {
  name    = "terragoat-allow-all"
  network = "default"

  allow {
    protocol = "all"
  }

  # VULN: 0.0.0.0/0 source ranges
  source_ranges = ["0.0.0.0/0"]
}

# VULN: SSH open to the world (CKV_GCP_75)
resource "google_compute_firewall" "allow_ssh" {
  name    = "terragoat-allow-ssh"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]
}
