# Reserved public IP for the web server.
resource "google_compute_address" "web_ip" {
  name         = "gcp-3tier-web-ip"
  region       = var.region
  address_type = "EXTERNAL"
  description  = "Static public IP for web tier"
}

# Public web server.
resource "google_compute_instance" "web" {
  name         = "gcp-3tier-web"
  machine_type = "e2-micro"
  zone         = var.zone
  tags         = ["web", "iap-ssh"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 10
      type  = "pd-standard"
    }
  }

  network_interface {
    network    = google_compute_network.vpc.id
    subnetwork = google_compute_subnetwork.subnet.id

    access_config {
      nat_ip = google_compute_address.web_ip.address
    }
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${trimspace(file(pathexpand(var.ssh_public_key_path)))}"
  }

  labels = local.common_labels
}

# Private application server.
resource "google_compute_instance" "app" {
  name         = "gcp-3tier-app"
  machine_type = "e2-micro"
  zone         = var.zone
  tags         = ["app", "iap-ssh"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 10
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
