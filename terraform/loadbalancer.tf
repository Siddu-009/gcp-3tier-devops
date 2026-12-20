# Global public IP for the HTTPS Load Balancer.
resource "google_compute_global_address" "lb_ip" {
  name         = "gcp-3tier-lb-ip"
  address_type = "EXTERNAL"
  ip_version   = "IPV4"
}

# Attach the existing web VM to an unmanaged instance group.
resource "google_compute_instance_group" "web" {
  name      = "gcp-3tier-web-group"
  zone      = var.zone
  instances = [google_compute_instance.web.self_link]

  named_port {
    name = "http"
    port = 80
  }
}

# Health check for the Nginx web tier.
resource "google_compute_health_check" "web" {
  name = "gcp-3tier-web-health-check"

  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 3

  http_health_check {
    port         = 80
    request_path = "/nginx-health"
  }
}

# Global backend service.
resource "google_compute_backend_service" "web" {
  name                  = "gcp-3tier-web-backend"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  timeout_sec           = 30
  health_checks         = [google_compute_health_check.web.id]

  backend {
    group           = google_compute_instance_group.web.self_link
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1.0
  }
}

# Google-managed SSL certificate.
resource "google_compute_managed_ssl_certificate" "web" {
  name = "gcp-3tier-managed-ssl"

  managed {
    domains = [
      "siddardha.online",
      "www.siddardha.online"
    ]
  }
}

# HTTPS URL map.
resource "google_compute_url_map" "https" {
  name            = "gcp-3tier-https-map"
  default_service = google_compute_backend_service.web.self_link
}

# HTTPS proxy.
resource "google_compute_target_https_proxy" "https" {
  name             = "gcp-3tier-https-proxy"
  url_map          = google_compute_url_map.https.self_link
  ssl_certificates = [google_compute_managed_ssl_certificate.web.id]
}

# Global HTTPS forwarding rule.
resource "google_compute_global_forwarding_rule" "https" {
  name                  = "gcp-3tier-https-forwarding-rule"
  target                = google_compute_target_https_proxy.https.self_link
  ip_address            = google_compute_global_address.lb_ip.address
  port_range            = "443"
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
}

# HTTP URL map: redirect all requests to HTTPS.
resource "google_compute_url_map" "http_redirect" {
  name = "gcp-3tier-http-redirect"

  default_url_redirect {
    https_redirect         = true
    strip_query            = false
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
  }
}

# HTTP proxy for HTTPS redirection.
resource "google_compute_target_http_proxy" "http" {
  name    = "gcp-3tier-http-proxy"
  url_map = google_compute_url_map.http_redirect.self_link
}

# Global HTTP forwarding rule.
resource "google_compute_global_forwarding_rule" "http" {
  name                  = "gcp-3tier-http-forwarding-rule"
  target                = google_compute_target_http_proxy.http.self_link
  ip_address            = google_compute_global_address.lb_ip.address
  port_range            = "80"
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
}

# Display the new Load Balancer IP.
output "load_balancer_ip" {
  description = "Global external IP of the HTTPS Load Balancer"
  value       = google_compute_global_address.lb_ip.address
}
