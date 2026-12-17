variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "europe-west4"
}

variable "zone" {
  description = "GCP zone"
  type        = string
  default     = "europe-west4-a"
}

variable "ssh_user" {
  description = "Linux SSH username"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key"
  type        = string
}

variable "network_name" {
  description = "Custom VPC name"
  type        = string
  default     = "gcp-3tier-vpc"
}

variable "subnet_name" {
  description = "Subnet name"
  type        = string
  default     = "gcp-3tier-subnet"
}

variable "subnet_cidr" {
  description = "Subnet CIDR range"
  type        = string
  default     = "10.10.1.0/24"
}
