# Quick Start Guide

## Overview

This is a comprehensive SRE infrastructure setup for on-premises environments. This guide provides a quick reference for getting started.

## Prerequisites

- VMware vSphere access
- GitLab instance
- Terraform >= 1.0
- Ansible >= 2.9
- kubectl
- Helm 3

## Quick Setup Steps

### 1. Clone and Initialize

```bash
git clone <repository-url>
cd onprep-Kub-observ-cicd-sre-readiness
./scripts/setup.sh
```

### 2. Configure Terraform

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

### 3. Provision Infrastructure

```bash
terraform init
terraform plan
terraform apply
```

### 4. Configure Ansible Inventory

```bash
cd ../ansible
cp inventory/production.example.yml inventory/production.yml
# Update with VM IPs from Terraform outputs
```

### 5. Run Base Setup

```bash
ansible-playbook -i inventory/production.yml playbooks/base-setup.yml
```

### 6. Deploy Rancher

```bash
ansible-playbook -i inventory/production.yml playbooks/rancher-setup.yml
```

### 7. Access Rancher and Create Cluster

1. Open Rancher UI: `https://<rancher-vm-ip>`
2. Complete initial setup
3. Create Kubernetes cluster
4. Download kubeconfig

### 8. Deploy Platform Services

```bash
kubectl apply -f kubernetes/keycloak/
kubectl apply -f kubernetes/vault/
```

### 9. Deploy Observability Stack

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm install prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --values observability/prometheus/prometheus-values.yaml

kubectl apply -f observability/opentelemetry/
```

### 10. Deploy Databases

```bash
kubectl apply -f kubernetes/databases/
```

### 11. Verify Deployment

```bash
./scripts/health-checks.sh
```

## MacBook Local Testing

For local testing on MacBook, see `MACBOOK_SETUP.md`. Quick option:

```bash
# Install Docker Desktop
brew install --cask docker

# Enable Kubernetes in Docker Desktop
# Then deploy to local cluster:
kubectl apply -f kubernetes/
```

## Key Commands

### Infrastructure

```bash
# Terraform
terraform plan
terraform apply
terraform destroy

# Ansible
ansible-playbook -i inventory/production.yml playbooks/<playbook>.yml
```

### Kubernetes

```bash
# Check cluster
kubectl get nodes
kubectl get pods --all-namespaces

# Deploy
kubectl apply -f kubernetes/<component>/

# Check logs
kubectl logs <pod-name> -n <namespace>

# Scale
kubectl scale deployment <name> --replicas=3 -n <namespace>
```

### Observability

```bash
# Access Grafana
kubectl port-forward -n monitoring svc/prometheus-grafana 3000:80

# Access Prometheus
kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090

# Check metrics
curl http://localhost:9090/api/v1/query?query=up
```

## Project Structure Quick Reference

```
.
├── terraform/              # Infrastructure provisioning
├── ansible/                # Configuration management
├── gitlab-ci/              # CI/CD pipelines
├── kubernetes/             # K8s manifests
│   ├── keycloak/
│   ├── vault/
│   ├── databases/
│   └── applications/
├── observability/          # Monitoring stack
├── monitoring/             # Custom metrics & health checks
└── scripts/                # Utility scripts
```

## Documentation Index

- **README.md**: Project overview
- **ARCHITECTURE.md**: Detailed architecture
- **DEPLOYMENT_PLAN.md**: Step-by-step deployment
- **OPERATIONAL_RUNBOOKS.md**: Operational procedures
- **SLO_SLA.md**: Service level definitions
- **FLOW_DIAGRAM.md**: Flow diagrams
- **CHALLENGES_AND_ADVANTAGES.md**: Analysis
- **MACBOOK_SETUP.md**: Local testing guide

## Common Tasks

### Deploy New Application

1. Create Kubernetes manifests in `kubernetes/applications/<app-name>/`
2. Add GitLab CI/CD pipeline
3. Deploy via pipeline or manually:
   ```bash
   kubectl apply -f kubernetes/applications/<app-name>/
   ```

### Add Custom Metrics

1. Instrument application with Prometheus metrics
2. Expose `/metrics` endpoint
3. Create ServiceMonitor:
   ```bash
   kubectl apply -f monitoring/metrics/<app>-servicemonitor.yaml
   ```

### Create Alert Rule

1. Edit `observability/alertmanager/rules.yaml`
2. Apply:
   ```bash
   kubectl apply -f observability/alertmanager/rules.yaml
   ```

### Backup Database

```bash
# MongoDB
./scripts/backup-mongodb.sh

# PostgreSQL
./scripts/backup-postgresql.sh
```

### Troubleshooting

1. Check pod status: `kubectl get pods --all-namespaces`
2. Check logs: `kubectl logs <pod-name> -n <namespace>`
3. Check events: `kubectl get events --all-namespaces`
4. Run health checks: `./scripts/health-checks.sh`

## Interview Preparation Tips

### Key Points to Highlight

1. **Infrastructure as Code**: Terraform for provisioning
2. **Configuration Management**: Ansible for automation
3. **CI/CD**: GitLab pipelines for deployments
4. **Observability**: Full stack monitoring
5. **Security**: Keycloak + Vault
6. **Operational Readiness**: Runbooks, SLOs, SLAs
7. **Multi-Project**: GitLab multi-project management

### Common Interview Questions

**Q: How do you handle secrets?**
A: HashiCorp Vault with Vault Agent Injector for automatic secret injection into pods.

**Q: How do you monitor the system?**
A: OpenTelemetry for instrumentation, Prometheus for metrics, Grafana for visualization, AlertManager for alerts.

**Q: How do you handle multi-project deployments?**
A: GitLab multi-project pipelines with shared templates, namespace isolation, and resource quotas.

**Q: What's your disaster recovery plan?**
A: Automated backups, documented restore procedures, regular DR testing, RPO/RTO targets.

**Q: How do you ensure high availability?**
A: Multi-node Kubernetes cluster, database replication, pod replicas, health checks, HPA.

## Next Steps

1. Review all documentation
2. Practice deployments locally
3. Understand each component
4. Prepare for common questions
5. Practice explaining the architecture

## Support

- Review runbooks for operational procedures
- Check flow diagrams for understanding data flow
- Refer to architecture docs for component details

Good luck with your interview! 🚀
