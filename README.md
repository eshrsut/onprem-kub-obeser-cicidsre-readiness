# On-Premises SRE Infrastructure - Complete Setup Guide

## Overview

This repository contains a complete infrastructure-as-code solution for deploying and managing an on-premises SRE environment with:
- **Rancher Kubernetes** cluster
- **Keycloak** for identity and access management
- **HashiCorp Vault** for secrets management
- **Observability Stack** (OpenTelemetry, Prometheus, Grafana, AlertManager)
- **Applications** with MongoDB and PostgreSQL databases
- **GitLab CI/CD** for automated deployments
- **Ansible** for configuration management
- **Terraform** for infrastructure provisioning

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    VMware vSphere Environment                    │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │  GitLab VM   │  │  Rancher VM  │  │  Control VM  │         │
│  │  (CI/CD)     │  │  (K8s Mgmt)  │  │  (Ansible)   │         │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘         │
│         │                  │                  │                 │
│         └──────────────────┼──────────────────┘                 │
│                            │                                    │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │              Kubernetes Cluster (Rancher)                 │ │
│  ├──────────────────────────────────────────────────────────┤ │
│  │                                                           │ │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐      │ │
│  │  │  Keycloak   │  │   Vault     │  │  Apps       │      │ │
│  │  │  (IAM)      │  │  (Secrets)  │  │  (Services) │      │ │
│  │  └─────────────┘  └─────────────┘  └─────────────┘      │ │
│  │                                                           │ │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐      │ │
│  │  │  MongoDB    │  │ PostgreSQL  │  │ Observability│      │ │
│  │  │  (Database) │  │  (Database) │  │   Stack     │      │ │
│  │  └─────────────┘  └─────────────┘  └─────────────┘      │ │
│  │                                                           │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │  OpenTelemetry │ Prometheus │ Grafana │ AlertMgr   │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

## Project Structure

```
.
├── README.md                          # This file
├── ARCHITECTURE.md                    # Detailed architecture documentation
├── DEPLOYMENT_PLAN.md                 # Step-by-step deployment plan
├── OPERATIONAL_RUNBOOKS.md            # Operational procedures and runbooks
├── SLO_SLA.md                         # Service Level Objectives and Agreements
├── MACBOOK_SETUP.md                   # Guide for local MacBook testing
│
├── terraform/                         # Infrastructure as Code
│   ├── main.tf                        # Main Terraform configuration
│   ├── variables.tf                   # Variable definitions
│   ├── outputs.tf                     # Output values
│   ├── vmware/                        # VMware provider configs
│   └── modules/                       # Reusable Terraform modules
│
├── ansible/                           # Configuration Management
│   ├── playbooks/
│   │   ├── rancher-setup.yml         # Rancher Kubernetes setup
│   │   ├── keycloak-setup.yml        # Keycloak installation
│   │   ├── vault-setup.yml           # Vault installation
│   │   ├── observability-setup.yml   # Observability stack
│   │   └── database-setup.yml        # Database setup
│   ├── roles/                         # Ansible roles
│   └── inventory/                     # Inventory files
│
├── gitlab-ci/                         # GitLab CI/CD Pipelines
│   ├── .gitlab-ci.yml                 # Main CI/CD pipeline
│   ├── pipelines/
│   │   ├── infrastructure.yml        # Infrastructure pipeline
│   │   ├── application.yml           # Application deployment
│   │   └── observability.yml         # Observability deployment
│   └── templates/                     # Pipeline templates
│
├── kubernetes/                        # Kubernetes Manifests
│   ├── keycloak/                      # Keycloak deployment
│   ├── vault/                         # Vault deployment
│   ├── observability/                 # Observability stack
│   ├── applications/                  # Application deployments
│   └── databases/                     # Database deployments
│
├── observability/                     # Observability Configurations
│   ├── prometheus/                    # Prometheus configs
│   ├── grafana/                       # Grafana dashboards
│   ├── alertmanager/                  # AlertManager rules
│   └── opentelemetry/                 # OpenTelemetry configs
│
├── monitoring/                        # Custom Metrics & Monitoring
│   ├── endpoints/                     # Health check endpoints
│   ├── metrics/                       # Custom metrics definitions
│   └── exporters/                     # Custom exporters
│
└── scripts/                           # Utility Scripts
    ├── setup.sh                       # Initial setup script
    ├── health-checks.sh               # Health check scripts
    └── backup.sh                      # Backup scripts
```

## Quick Start

### Prerequisites

- VMware vSphere environment access
- GitLab instance (or GitLab.com account)
- Ansible installed (>= 2.9)
- Terraform installed (>= 1.0)
- kubectl installed
- Access to target VMs

### Deployment Steps

1. **Clone and Setup**
   ```bash
   git clone <repository-url>
   cd onprep-Kub-observ-cicd-sre-readiness
   ./scripts/setup.sh
   ```

2. **Configure Variables**
   ```bash
   cp terraform/terraform.tfvars.example terraform/terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

3. **Provision Infrastructure**
   ```bash
   cd terraform
   terraform init
   terraform plan
   terraform apply
   ```

4. **Configure with Ansible**
   ```bash
   cd ansible
   ansible-playbook -i inventory/production playbooks/rancher-setup.yml
   ```

5. **Deploy via GitLab CI/CD**
   - Push code to GitLab
   - Pipelines will automatically trigger
   - Monitor deployment in GitLab CI/CD

## Key Features

### Infrastructure Automation
- **Terraform**: Infrastructure provisioning and lifecycle management
- **VMware Integration**: VM creation and network configuration
- **Idempotent Operations**: Safe to run multiple times

### Configuration Management
- **Ansible**: Automated configuration of all components
- **Role-based**: Modular and reusable playbooks
- **Inventory Management**: Environment-specific configurations

### CI/CD Pipeline
- **GitLab CI/CD**: Automated testing and deployment
- **Multi-project Support**: Manage multiple applications
- **Environment Promotion**: Dev → Staging → Production

### Observability
- **OpenTelemetry**: Distributed tracing and metrics
- **Prometheus**: Metrics collection and storage
- **Grafana**: Visualization and dashboards
- **AlertManager**: Alert routing and notification

### Security
- **Keycloak**: Centralized authentication and authorization
- **Vault**: Secrets management and encryption
- **RBAC**: Role-based access control

## Operational Readiness

- **Runbooks**: Step-by-step operational procedures
- **SLO/SLA**: Defined service level objectives
- **Monitoring**: Comprehensive health checks and metrics
- **Alerting**: Proactive issue detection
- **ITIL Processes**: Incident, change, and problem management

## Documentation

- [Architecture Details](ARCHITECTURE.md)
- [Deployment Plan](DEPLOYMENT_PLAN.md)
- [Operational Runbooks](OPERATIONAL_RUNBOOKS.md)
- [SLO/SLA Definitions](SLO_SLA.md)
- [MacBook Setup Guide](MACBOOK_SETUP.md)

## Challenges & Solutions

### Challenge 1: On-Premises Complexity
**Solution**: Use Terraform with VMware provider for consistent infrastructure provisioning

### Challenge 2: Multi-Project Management
**Solution**: GitLab CI/CD with project templates and shared pipelines

### Challenge 3: Observability at Scale
**Solution**: OpenTelemetry for standardized instrumentation, Prometheus for metrics, Grafana for visualization

### Challenge 4: Secrets Management
**Solution**: Vault integration with Kubernetes secrets operator

### Challenge 5: Database Management
**Solution**: StatefulSets with persistent volumes and automated backups

## Advantages

1. **Infrastructure as Code**: Version controlled, repeatable deployments
2. **Automation**: Reduced manual errors and faster deployments
3. **Observability**: Full visibility into system health and performance
4. **Security**: Centralized IAM and secrets management
5. **Scalability**: Easy to scale components independently
6. **Disaster Recovery**: Automated backup and restore procedures

## Support

For questions or issues, please refer to the operational runbooks or create an issue in the repository.

## License

This project is for interview preparation and learning purposes.
