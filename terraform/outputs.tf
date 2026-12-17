output "vpc_name" {
  value = google_compute_network.vpc.name
}

output "subnet_name" {
  value = google_compute_subnetwork.subnet.name
}

output "subnet_cidr" {
  value = google_compute_subnetwork.subnet.ip_cidr_range
}

output "web_public_ip" {
  description = "Static public IP of the web server"
  value       = google_compute_address.web_ip.address
}

output "web_private_ip" {
  value = google_compute_instance.web.network_interface[0].network_ip
}

output "app_private_ip" {
  value = google_compute_instance.app.network_interface[0].network_ip
}

output "database_private_ip" {
  value = google_compute_instance.database.network_interface[0].network_ip
}

output "web_instance_name" {
  value = google_compute_instance.web.name
}

output "app_instance_name" {
  value = google_compute_instance.app.name
}

output "database_instance_name" {
  value = google_compute_instance.database.name
}

output "vpc_id" {
  description = "Created VPC ID"
  value       = google_compute_network.vpc.id
}
