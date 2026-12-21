# GCP Three-Tier DevOps Project

A three-tier application deployment on **Google Cloud Platform (GCP)**, provisioned using Terraform and configured using Ansible.

This project demonstrates Infrastructure as Code (IaC), configuration management, secure networking, application deployment, database integration, load balancing, and monitoring configuration.

## Architecture

The application follows a three-tier architecture:

1. **Presentation Tier:** Nginx serves the NovaStore e-commerce frontend.
2. **Application Tier:** Python Flask application served through Gunicorn.
3. **Database Tier:** PostgreSQL hosted on a private Compute Engine VM.

The infrastructure is provisioned in a custom GCP network, with private communication between application and database tiers.

## Technology Stack

| Area | Technologies |
|---|---|
| Cloud | Google Cloud Platform |
| IaC | Terraform |
| Configuration Management | Ansible |
| Secrets Management | Ansible Vault |
| Frontend | HTML, CSS, JavaScript |
| Web Server | Nginx |
| Backend | Python, Flask, Gunicorn |
| Database | PostgreSQL |
| Monitoring Configuration | Prometheus, Grafana, Node Exporter |
| Version Control | Git, GitHub |
| Automation | GitHub Actions |
| Networking | VPC, Firewall, Cloud NAT, Load Balancing, Cloud DNS |

## Infrastructure Components

- Custom VPC and subnet.
- Three Compute Engine virtual machines.
- Private IP communication between application and database servers.
- Firewall rules for controlled network access.
- Cloud Router and Cloud NAT.
- IAM and Cloud Storage resources.
- Static external IP address.
- Google Cloud Load Balancer with backend health checks.
- Custom domain and DNS configuration.

Terraform manages the infrastructure resources and keeps infrastructure provisioning separate from application configuration.

## Application Components

### Frontend
- NovaStore e-commerce demonstration storefront.
- Product catalogue with search and category filtering.
- Browser-side shopping cart.
- Nginx serves frontend files and reverse-proxies API requests.

### Backend
- Python Flask application.
- Gunicorn application server.
- Health and database connectivity endpoints.
- Demo items API.
- Order submission endpoint.

### Database
- PostgreSQL hosted on a private VM.
- Application-to-database communication over the private network.
- Database tables for orders and order items.

**Note:** This is a demonstration application, not a production e-commerce platform. Payment processing and a fully persistent customer shopping cart are not implemented.

## Infrastructure Automation with Terraform

Terraform provisions:
- VPC and subnet.
- Firewall rules.
- Compute Engine instances.
- Network routing and Cloud NAT.
- IAM and storage resources.
- Load-balancing resources.

## Configuration Management with Ansible

Ansible playbooks automate:
- PostgreSQL installation and configuration.
- Flask application deployment.
- Nginx installation and frontend deployment.
- Systemd service configuration.
- Monitoring and Grafana provisioning configuration.

Reusable templates, inventory files, and playbooks help maintain consistent server configuration.

## Security

- Ansible Vault for sensitive configuration.
- Private networking for application and database communication.
- Restricted firewall access.
- SSH access through configured GCP authentication.
- Monitoring interfaces are intended to be accessed privately.
- Secrets, private keys, Terraform state, and local credentials are excluded from Git.

## Monitoring

The repository includes Terraform and Ansible configuration for:
- Prometheus metrics collection.
- Node Exporter on infrastructure VMs.
- Grafana provisioning.
- Prometheus as the Grafana data source.

Monitoring deployment was not included in the latest time-limited lab run. These configurations are available in the repository for deployment and verification.

## Domain, Load Balancing and HTTPS

The project includes:
- Custom domain DNS records.
- Google Cloud Load Balancing.
- Backend health checks.
- Google-managed SSL certificate configuration.
- HTTPS forwarding and HTTP-to-HTTPS redirection configuration.

The managed certificate was still provisioning during the latest lab verification. Therefore, successful HTTPS access through the load balancer remains to be confirmed.

## Application Endpoints

| Endpoint | Purpose |
|---|---|
| `/` | NovaStore frontend |
| `/health` | Flask health check |
| `/db-check` | Database connectivity check |
| `/items` | Demo products API |
| `/nginx-health` | Nginx health check |

## Deployment Workflow

1. Configure GCP project and authentication.
2. Initialize and validate Terraform.
3. Provision cloud infrastructure.
4. Configure Ansible inventory using Terraform outputs.
5. Create encrypted Ansible Vault variables.
6. Deploy the database tier.
7. Deploy the application tier.
8. Deploy the web tier.
9. Configure monitoring when required.
10. Verify application endpoints, database connectivity, and infrastructure health.

### Terraform Commands

Run from the `terraform` directory:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Provide the required project, region, zone, SSH username, and public key variables.

### Ansible Commands

Run from the `ansible` directory after configuring inventory, SSH access, and Vault variables:

```bash
ansible-playbook playbooks/database.yml --ask-vault-pass
ansible-playbook playbooks/app.yml --ask-vault-pass
ansible-playbook playbooks/web.yml --ask-vault-pass
```

Monitoring configuration can be deployed using the monitoring and Grafana provisioning playbooks when required.

## Validation

The project work included:
- Terraform formatting and validation.
- Ansible syntax and connectivity checks.
- Nginx configuration validation.
- Frontend access verification.
- Flask health endpoint testing.
- PostgreSQL connectivity testing.
- Load balancer backend health verification.
- DNS resolution checks.

Monitoring and load-balancer HTTPS should be independently verified before considering those components fully operational.

## Repository Structure

```text
gcp-3tier-devops/
├── .github/
│   └── workflows/
├── terraform/
│   ├── main.tf
│   ├── network.tf
│   ├── compute.tf
│   ├── database.tf
│   ├── iam.tf
│   ├── storage.tf
│   ├── monitoring.tf
│   └── outputs.tf
├── ansible/
│   ├── inventory/
│   ├── group_vars/
│   ├── playbooks/
│   ├── templates/
│   └── app/
├── frontend/
├── application/
├── monitoring/
├── scripts/
└── README.md
```

## Future Enhancements

- Complete and verify Google-managed HTTPS activation.
- Deploy and validate Prometheus and Grafana in the active environment.
- Add automated application build and deployment workflows.
- Implement a fully persistent shopping cart and payment integration.
- Add automated database backup and recovery.
- Add monitoring alert rules and notification integration.

## Author

**DevOps / Cloud Engineering Project**

GitHub: [Siddu-009](https://github.com/Siddu-009)

Repository: [gcp-3tier-devops](https://github.com/Siddu-009/gcp-3tier-devops)
