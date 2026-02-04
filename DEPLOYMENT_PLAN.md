# Deployment Plan - Step by Step Guide

## Overview

This document provides a comprehensive, step-by-step deployment plan for the entire on-premises SRE infrastructure.

## Prerequisites Checklist

- [ ] VMware vSphere access with appropriate permissions
- [ ] Network configuration (VLANs, IP ranges, DNS)
- [ ] Storage allocated (datastores, storage policies)
- [ ] GitLab instance accessible
- [ ] SSH access to target VMs
- [ ] Terraform >= 1.0 installed
- [ ] Ansible >= 2.9 installed
- [ ] kubectl installed
- [ ] Docker installed (for local testing)
- [ ] Helm 3 installed (for some deployments)

## Phase 1: Infrastructure Provisioning (Terraform)

### Step 1.1: Configure Terraform Variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your VMware credentials and VM specifications
```

**Required Variables:**
- `vsphere_server`: vCenter server address
- `vsphere_user`: vCenter username
- `vsphere_password`: vCenter password
- `datacenter`: Datacenter name
- `cluster`: Cluster name
- `datastore`: Datastore name
- `network`: Network/VLAN name
- `vm_count`: Number of VMs to create
- `vm_cpu`: CPU cores per VM
- `vm_memory`: Memory in MB per VM
- `vm_disk`: Disk size in GB

### Step 1.2: Initialize Terraform

```bash
terraform init
```

This will:
- Download VMware provider
- Initialize backend (if configured)
- Download required modules

### Step 1.3: Plan Infrastructure

```bash
terraform plan -out=tfplan
```

Review the plan to ensure:
- Correct number of VMs
- Correct resource allocation
- Correct network configuration

### Step 1.4: Apply Infrastructure

```bash
terraform apply tfplan
```

**Expected Output:**
- VMs created and powered on
- IP addresses assigned
- SSH access configured

**Verification:**
```bash
terraform output
# Verify VM IPs are accessible
ping <vm-ip>
ssh <vm-ip>
```

### Step 1.5: Update Ansible Inventory

```bash
cd ../ansible/inventory
# Update production.yml with Terraform outputs
```

## Phase 2: Base System Configuration (Ansible)

### Step 2.1: Configure Ansible Inventory

```bash
cd ansible
# Edit inventory/production.yml with actual VM IPs
```

### Step 2.2: Run Base Configuration Playbook

```bash
ansible-playbook -i inventory/production.yml playbooks/base-setup.yml
```

**This playbook will:**
- Update system packages
- Install Docker
- Configure firewall rules
- Set up SSH keys
- Configure time synchronization (NTP)
- Install required tools (kubectl, helm, etc.)

**Verification:**
```bash
ansible all -i inventory/production.yml -m shell -a "docker --version"
ansible all -i inventory/production.yml -m shell -a "kubectl version --client"
```

## Phase 3: Rancher Kubernetes Setup

### Step 3.1: Install Rancher

```bash
ansible-playbook -i inventory/production.yml playbooks/rancher-setup.yml
```

**This playbook will:**
- Install Rancher on the management VM
- Configure Rancher server
- Set up admin user
- Configure SSL certificates

**Verification:**
```bash
# Access Rancher UI
curl -k https://<rancher-vm-ip>
# Login and verify admin access
```

### Step 3.2: Create Kubernetes Cluster via Rancher

**Option A: Via Rancher UI**
1. Login to Rancher UI
2. Navigate to "Clusters" → "Create"
3. Select "Custom" cluster
4. Configure cluster settings:
   - Cluster name
   - Kubernetes version
   - Network provider (Calico/Flannel)
   - Cloud provider (None for on-prem)
5. Add nodes:
   - Copy registration command
   - Run on each node VM
6. Wait for cluster to be active

**Option B: Via Ansible (Automated)**
```bash
ansible-playbook -i inventory/production.yml playbooks/rancher-cluster-setup.yml \
  -e rancher_url=https://<rancher-vm-ip> \
  -e cluster_name=production \
  -e k8s_version=v1.28.0
```

### Step 3.3: Configure kubectl

```bash
# Download kubeconfig from Rancher
# Save to ~/.kube/config
kubectl get nodes
kubectl get namespaces
```

## Phase 4: Platform Services Deployment

### Step 4.1: Deploy Keycloak

```bash
# Create namespace
kubectl create namespace keycloak

# Deploy PostgreSQL for Keycloak
kubectl apply -f kubernetes/keycloak/postgresql.yaml

# Wait for PostgreSQL to be ready
kubectl wait --for=condition=ready pod -l app=postgresql -n keycloak --timeout=300s

# Deploy Keycloak
kubectl apply -f kubernetes/keycloak/keycloak.yaml

# Verify deployment
kubectl get pods -n keycloak
kubectl get svc -n keycloak
```

**Configuration:**
- Access Keycloak admin console
- Create realms
- Configure clients
- Set up user federation

### Step 4.2: Deploy Vault

```bash
# Create namespace
kubectl create namespace vault

# Deploy Vault
kubectl apply -f kubernetes/vault/vault.yaml

# Initialize Vault
kubectl exec -it vault-0 -n vault -- vault operator init

# Unseal Vault (save unseal keys securely)
kubectl exec -it vault-0 -n vault -- vault operator unseal <key1>
kubectl exec -it vault-0 -n vault -- vault operator unseal <key2>
kubectl exec -it vault-0 -n vault -- vault operator unseal <key3>

# Verify Vault status
kubectl exec -it vault-0 -n vault -- vault status
```

**Configuration:**
- Enable Kubernetes auth
- Configure policies
- Set up secrets engines

### Step 4.3: Configure Vault Integration

```bash
# Install Vault Agent Injector
helm repo add hashicorp https://helm.releases.hashicorp.com
helm install vault hashicorp/vault \
  --set injector.enabled=true \
  --namespace vault

# Configure Kubernetes auth
kubectl apply -f kubernetes/vault/auth-config.yaml
```

## Phase 5: Observability Stack Deployment

### Step 5.1: Deploy Prometheus Operator

```bash
# Add Prometheus Operator Helm repo
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# Create monitoring namespace
kubectl create namespace monitoring

# Install Prometheus Operator
helm install prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --values observability/prometheus/values.yaml
```

### Step 5.2: Deploy OpenTelemetry Collector

```bash
# Deploy OpenTelemetry Collector as DaemonSet
kubectl apply -f observability/opentelemetry/collector.yaml

# Verify deployment
kubectl get daemonset -n monitoring opentelemetry-collector
```

### Step 5.3: Configure ServiceMonitors

```bash
# Apply ServiceMonitor CRDs for application services
kubectl apply -f observability/prometheus/servicemonitors/
```

### Step 5.4: Deploy Grafana Dashboards

```bash
# Import dashboards
kubectl apply -f observability/grafana/dashboards/

# Access Grafana
# Get admin password
kubectl get secret --namespace monitoring prometheus-grafana \
  -o jsonpath="{.data.admin-password}" | base64 --decode
```

### Step 5.5: Configure AlertManager

```bash
# Apply AlertManager configuration
kubectl apply -f observability/alertmanager/config.yaml

# Apply alert rules
kubectl apply -f observability/alertmanager/rules/
```

## Phase 6: Database Deployment

### Step 6.1: Deploy MongoDB

```bash
# Create namespace
kubectl create namespace databases

# Deploy MongoDB StatefulSet
kubectl apply -f kubernetes/databases/mongodb/

# Initialize replica set
kubectl exec -it mongodb-0 -n databases -- mongosh --eval "rs.initiate()"

# Verify deployment
kubectl get pods -n databases
kubectl get svc -n databases
```

### Step 6.2: Deploy PostgreSQL

```bash
# Deploy PostgreSQL StatefulSet
kubectl apply -f kubernetes/databases/postgresql/

# Verify deployment
kubectl get pods -n databases
kubectl get svc -n databases

# Create databases and users
kubectl exec -it postgresql-0 -n databases -- psql -U postgres -c "CREATE DATABASE appdb;"
```

### Step 6.3: Configure Database Backups

```bash
# Deploy backup jobs
kubectl apply -f kubernetes/databases/backups/

# Verify cron jobs
kubectl get cronjobs -n databases
```

## Phase 7: GitLab CI/CD Setup

### Step 7.1: Configure GitLab Runner

```bash
# Register GitLab Runner on runner VM
gitlab-runner register \
  --url https://<gitlab-url> \
  --registration-token <token> \
  --executor docker \
  --docker-image docker:latest \
  --tag-list kubernetes,docker
```

### Step 7.2: Configure GitLab Kubernetes Integration

1. In GitLab UI:
   - Go to Project → Settings → CI/CD → Kubernetes
   - Add Kubernetes cluster
   - Use Rancher kubeconfig
   - Configure namespace per project

### Step 7.3: Test CI/CD Pipeline

```bash
# Push code to GitLab
git add .
git commit -m "Initial setup"
git push origin main

# Monitor pipeline in GitLab UI
# Verify deployment to Kubernetes
```

## Phase 8: Application Deployment

### Step 8.1: Deploy Sample Applications

```bash
# Create application namespace
kubectl create namespace app-team-1

# Deploy application
kubectl apply -f kubernetes/applications/app1/

# Verify deployment
kubectl get pods -n app-team-1
kubectl get svc -n app-team-1
```

### Step 8.2: Configure Ingress

```bash
# Deploy NGINX Ingress Controller (if not already deployed)
kubectl apply -f kubernetes/ingress/nginx-ingress.yaml

# Create Ingress resources
kubectl apply -f kubernetes/applications/app1/ingress.yaml
```

### Step 8.3: Configure Application Monitoring

```bash
# Apply ServiceMonitor for application
kubectl apply -f monitoring/metrics/app1-servicemonitor.yaml

# Verify metrics in Prometheus
# Check Grafana dashboard
```

## Phase 9: Security Hardening

### Step 9.1: Configure Network Policies

```bash
# Apply network policies
kubectl apply -f kubernetes/security/network-policies/
```

### Step 9.2: Configure Pod Security Standards

```bash
# Apply Pod Security Standards
kubectl apply -f kubernetes/security/pod-security/
```

### Step 9.3: Enable RBAC

```bash
# Configure RBAC roles
kubectl apply -f kubernetes/security/rbac/
```

## Phase 10: Validation and Testing

### Step 10.1: Health Checks

```bash
# Run health check script
./scripts/health-checks.sh
```

**Checks:**
- Kubernetes cluster health
- All pods running
- Services accessible
- Databases connected
- Observability stack functional

### Step 10.2: Load Testing

```bash
# Deploy load testing tool
kubectl apply -f kubernetes/testing/load-test.yaml

# Run load tests
# Monitor metrics in Grafana
```

### Step 10.3: Disaster Recovery Test

```bash
# Test backup restoration
./scripts/test-backup-restore.sh

# Test failover scenarios
./scripts/test-failover.sh
```

## Post-Deployment Tasks

### 1. Documentation
- [ ] Update runbooks with actual IPs and credentials
- [ ] Document custom configurations
- [ ] Create architecture diagrams

### 2. Monitoring Setup
- [ ] Configure alerting channels
- [ ] Set up on-call rotation
- [ ] Create custom dashboards

### 3. Access Management
- [ ] Create user accounts in Keycloak
- [ ] Configure RBAC in Kubernetes
- [ ] Set up GitLab access

### 4. Backup Verification
- [ ] Verify backup jobs are running
- [ ] Test restore procedures
- [ ] Document backup retention

## Rollback Procedures

### Infrastructure Rollback
```bash
cd terraform
terraform destroy  # Use with caution!
```

### Application Rollback
```bash
# Via GitLab CI/CD
# Or manually:
kubectl rollout undo deployment/<app-name> -n <namespace>
```

### Configuration Rollback
```bash
# Revert Ansible playbook
ansible-playbook -i inventory/production.yml playbooks/rollback.yml
```

## Troubleshooting Guide

### Common Issues

**Issue: VMs not accessible**
- Check network configuration
- Verify firewall rules
- Check VMware network settings

**Issue: Kubernetes nodes not joining**
- Check Rancher registration command
- Verify network connectivity
- Check system requirements

**Issue: Pods not starting**
- Check resource limits
- Verify image pull secrets
- Check persistent volume claims

**Issue: Database connection failures**
- Verify service endpoints
- Check network policies
- Verify credentials in Vault

## Timeline Estimate

- **Phase 1**: 2-4 hours
- **Phase 2**: 1-2 hours
- **Phase 3**: 2-3 hours
- **Phase 4**: 2-3 hours
- **Phase 5**: 2-3 hours
- **Phase 6**: 1-2 hours
- **Phase 7**: 1-2 hours
- **Phase 8**: 2-4 hours
- **Phase 9**: 1-2 hours
- **Phase 10**: 2-3 hours

**Total Estimated Time**: 16-26 hours

## Next Steps

After successful deployment:
1. Review operational runbooks
2. Set up monitoring alerts
3. Conduct team training
4. Plan for scaling
5. Schedule regular maintenance windows
