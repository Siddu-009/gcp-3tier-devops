resource "google_compute_network" "vpc" {
  name                    = var.network_name
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  description = "Custom VPC for three-tier DevOps architecture"
}

resource "google_compute_subnetwork" "subnet" {
  name                     = var.subnet_name
  ip_cidr_range            = var.subnet_cidr
  region                   = var.region
  network                  = google_compute_network.vpc.id
  private_ip_google_access = true

  description = "Subnet for web, application and database tiers"
}

# SSH access through Google Identity-Aware Proxy only.
resource "google_compute_firewall" "allow_iap_ssh" {
  name      = "gcp-3tier-allow-iap-ssh"
  network   = google_compute_network.vpc.name
  direction = "INGRESS"

  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["iap-ssh"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  description = "Allow SSH through Google IAP"
}

# Public traffic is allowed only to the web tier.
resource "google_compute_firewall" "allow_web_http_https" {
  name      = "gcp-3tier-allow-web"
  network   = google_compute_network.vpc.name
  direction = "INGRESS"

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["web"]

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  description = "Allow public HTTP and HTTPS to web tier"
}

# Web tier to application tier.
resource "google_compute_firewall" "web_to_app" {
  name      = "gcp-3tier-web-to-app"
  network   = google_compute_network.vpc.name
  direction = "INGRESS"

  source_tags = ["web"]
  target_tags = ["app"]

  allow {
    protocol = "tcp"
    ports    = ["8080"]
  }

  description = "Allow web tier to reach application tier"
}

# Application tier to PostgreSQL database tier.
resource "google_compute_firewall" "app_to_database" {
  name      = "gcp-3tier-app-to-database"
  network   = google_compute_network.vpc.name
  direction = "INGRESS"

  source_tags = ["app"]
  target_tags = ["database"]

  allow {
    protocol = "tcp"
    ports    = ["5432"]
  }

  description = "Allow application tier to reach PostgreSQL"
}

# Cloud Router for private VM outbound connectivity.
resource "google_compute_router" "router" {
  name    = "gcp-3tier-router"
  region  = var.region
  network = google_compute_network.vpc.id
}

# Cloud NAT provides outbound internet access without public VM IPs.
resource "google_compute_router_nat" "nat" {
  name                               = "gcp-3tier-nat"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.subnet.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

# Temporary SSH access from the current Cloud Shell public IP.
resource "google_compute_firewall" "allow_cloudshell_ssh" {
  name      = "gcp-3tier-allow-cloudshell-ssh"
  network   = google_compute_network.vpc.name
  direction = "INGRESS"

  source_ranges = ["34.21.214.127/32"]
  target_tags   = ["web"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  description = "Temporary SSH access from Cloud Shell"
}

# Allow the web VM to SSH into private application and database VMs.
resource "google_compute_firewall" "web_to_private_ssh" {
  name      = "gcp-3tier-web-to-private-ssh"
  network   = google_compute_network.vpc.name
  direction = "INGRESS"

  source_tags = ["web"]
  target_tags = ["app", "database"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  description = "Allow SSH from web bastion to private application and database tiers"
}

# Allow Prometheus on the web VM to scrape Node Exporter on private VMs.
resource "google_compute_firewall" "prometheus_to_exporters" {
  name      = "gcp-3tier-prometheus-to-exporters"
  network   = google_compute_network.vpc.name
  direction = "INGRESS"

  source_tags = ["web"]
  target_tags = ["app", "database"]

  allow {
    protocol = "tcp"
    ports    = ["9100"]
  }

  description = "Allow Prometheus on web VM to scrape private VM Node Exporters"
}
