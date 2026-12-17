# Private database server.
resource "google_compute_instance" "database" {
  name         = "gcp-3tier-db"
  machine_type = "e2-small"
  zone         = var.zone
  tags         = ["database", "iap-ssh"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 20
      type  = "pd-standard"
    }
  }

  network_interface {
    network    = google_compute_network.vpc.id
    subnetwork = google_compute_subnetwork.subnet.id
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${trimspace(file(pathexpand(var.ssh_public_key_path)))}"
  }

  labels = local.common_labels
}
