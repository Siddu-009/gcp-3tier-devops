# GCP Three-Tier DevOps Project

A three-tier application deployment on Google Cloud Platform (GCP).
Terraform provisions the infrastructure, while Ansible configures servers and deploys the application.

The project demonstrates Infrastructure as Code (IaC), configuration management, secure secret handling, application deployment, and infrastructure monitoring.

## Project Overview

The project contains three main layers:

1. **Presentation Layer:** Nginx serves the NovaStore e-commerce demo frontend.
2. **Application Layer:** Python Flask application served using Gunicorn.
3. **Database Layer:** PostgreSQL database hosted on a private VM.

Prometheus and Grafana provide infrastructure monitoring.

## Architecture

```mermaid
flowchart TB
    U["User / Browser"]
    W["Web VM - Nginx"]
    F["NovaStore Frontend"]
    A["App VM - Flask + Gunicorn"]
    D[("Database VM - PostgreSQL")]
    P["Prometheus"]
    G["Grafana"]
    N1["Node Exporter - Web"]
    N2["Node Exporter - App"]
    N3["Node Exporter - Database"]

    U --> W
    W --> F
    W --> A
    A --> D

    N1 --> P
    N2 --> P
    N3 --> P
    P --> G
```

### Infrastructure

- Custom Google Cloud VPC and subnet
- Three Compute Engine virtual machines
- Private IP communication between application and database tiers
- Firewall rules for controlled network access
- Cloud Router and Cloud NAT
- IAM and Cloud Storage resources
- Terraform-managed infrastructure

## Technology Stack

| Area | Technologies |
|---|---|
| Cloud | Google Cloud Platform |
| Infrastructure as Code | Terraform |
| Configuration Management | Ansible |
| Secrets Management | Ansible Vault |
| Frontend | HTML, CSS, JavaScript |
| Web Server | Nginx |
| Backend | Python, Flask, Gunicorn |
| Database | PostgreSQL |
| Monitoring | Prometheus, Grafana |
| Metrics Exporter | Node Exporter |
| Version Control | Git, GitHub |
| Automation | GitHub Actions |

## Project Features

### Infrastructure Provisioning
- Provision cloud infrastructure using Terraform.
- Create a custom VPC, subnet, firewall rules, VMs, and supporting resources.
- Keep infrastructure configuration separate from server configuration.

### Configuration Management
- Use Ansible playbooks to configure the database, application, web, and monitoring servers.
- Maintain reusable templates and inventory configuration.
- Deploy application services using systemd.

### Secure Configuration
- Store database credentials using Ansible Vault.
- Keep secret files, Terraform state, credentials, and local environment files out of Git.
- Restrict application and database communication to private network paths.

### Application Deployment
- Serve the NovaStore storefront through Nginx.
- Reverse-proxy application API requests to the Flask backend.
- Connect the Flask backend to PostgreSQL.

### Monitoring
- Install Node Exporter on all three VMs.
- Configure Prometheus to scrape system metrics.
- Use Grafana with Prometheus as its data source.
- Access Grafana through a secure SSH tunnel rather than exposing its port publicly.

## Application Endpoints

The web VM serves the frontend and proxies API requests to Flask.

| Endpoint | Purpose |
|---|---|
| `/` | NovaStore storefront |
| `/health` | Backend health check |
| `/db-check` | PostgreSQL connectivity check |
| `/items` | Demo application items API |
| `/nginx-health` | Nginx health check |

The storefront includes a sample product catalogue, search, category filtering, and a browser-side shopping cart. The cart uses demo data; checkout and payment processing are not implemented.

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
│   ├── outputs.tf
│   └── variables.tf
├── ansible/
│   ├── inventory/
│   ├── group_vars/
│   ├── playbooks/
│   ├── templates/
│   └── app/
├── frontend/
│   └── index.html
├── application/
├── monitoring/
├── scripts/
└── README.md
```

## Deployment Workflow

The deployment follows this sequence:

1. Configure GCP project details and authentication.
2. Initialize and validate Terraform.
3. Provision the network, VMs, and supporting infrastructure.
4. Configure the Ansible inventory using the Terraform outputs.
5. Create the required encrypted Ansible Vault variables.
6. Run the database playbook.
7. Run the application playbook.
8. Run the web playbook to deploy Nginx and the frontend.
9. Run monitoring and Grafana provisioning playbooks.
10. Verify the frontend, backend, database connection, and monitoring targets.

### Terraform

From the `terraform` directory:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Supply the required project, region, zone, SSH username, and public key variables according to `terraform/variables.tf`.

### Ansible

From the `ansible` directory, activate your Ansible environment and configure the inventory and Vault variables for your own deployment.

Validate playbooks:

```bash
ansible-playbook playbooks/database.yml --syntax-check --ask-vault-pass
ansible-playbook playbooks/app.yml --syntax-check --ask-vault-pass
ansible-playbook playbooks/web.yml --syntax-check --ask-vault-pass
ansible-playbook playbooks/monitoring.yml --syntax-check --ask-vault-pass
ansible-playbook playbooks/grafana-provisioning.yml --syntax-check --ask-vault-pass
```

Deploy in order:

```bash
ansible-playbook playbooks/database.yml --ask-vault-pass
ansible-playbook playbooks/app.yml --ask-vault-pass
ansible-playbook playbooks/web.yml --ask-vault-pass
ansible-playbook playbooks/monitoring.yml --ask-vault-pass
ansible-playbook playbooks/grafana-provisioning.yml --ask-vault-pass
```

These commands assume your inventory, SSH access, and Vault variables are configured correctly.

## Security Considerations

- Application and database VMs use private IP addresses.
- Database access is restricted to the application tier.
- Ansible Vault protects sensitive configuration values.
- Grafana and Prometheus are not exposed through public firewall rules.
- SSH access uses the configured GCP/OS Login authentication.
- Do not commit Vault files, passwords, private keys, service-account credentials, Terraform state, or local lab-specific inventory details.

## Validation

The deployment was tested with:

- Terraform formatting and validation checks.
- Ansible playbook syntax checks.
- Ansible connectivity checks against all three VMs.
- Nginx configuration validation.
- Frontend access through the web VM.
- Flask health endpoint verification.
- PostgreSQL connectivity verification.
- Prometheus target status verification.
- Grafana login and dashboard access.

## Future Improvements

- Configure a custom domain and HTTPS.
- Integrate the storefront with database-backed product data.
- Implement persistent shopping cart and checkout functionality.
- Add automated application build and deployment pipelines.
- Add alerting and notification rules in Prometheus/Grafana.
- Improve backup and recovery automation.

## Author

**DevOps / Cloud Engineering Project**

GitHub: [Siddu-009](https://github.com/Siddu-009)

Project Repository: [gcp-3tier-devops](https://github.com/Siddu-009/gcp-3tier-devops)
