# MacBook Setup Guide for Local Testing

## Overview

This guide explains how to set up a local testing environment on your MacBook to practice and test the SRE infrastructure setup before deploying to the actual on-premises environment.

## Prerequisites

- macOS (tested on macOS 13+)
- At least 16GB RAM (32GB recommended)
- At least 100GB free disk space
- Administrator access

## Option 1: Using Multipass (Recommended for Kubernetes)

Multipass is a lightweight VM manager that's perfect for running Ubuntu VMs on macOS.

### Installation

```bash
# Install Multipass via Homebrew
brew install multipass

# Verify installation
multipass version
```

### Create VMs for Kubernetes Cluster

```bash
# Create control plane node
multipass launch --name k8s-control --cpus 2 --mem 4G --disk 20G

# Create worker nodes
multipass launch --name k8s-worker1 --cpus 2 --mem 4G --disk 20G
multipass launch --name k8s-worker2 --cpus 2 --mem 4G --disk 20G

# List VMs
multipass list
```

### Setup Kubernetes on Multipass VMs

```bash
# Get shell access to control plane
multipass shell k8s-control

# On the VM, install Kubernetes (see scripts/setup-k8s-multipass.sh)
# Or use the provided Ansible playbook
```

### Access VMs

```bash
# Get IP addresses
multipass info k8s-control

# SSH into VM
multipass shell k8s-control

# Or use regular SSH
ssh ubuntu@<vm-ip>
```

## Option 2: Using Docker Desktop with Kubernetes

Docker Desktop includes Kubernetes support and is easier to set up for local development.

### Installation

```bash
# Install Docker Desktop
brew install --cask docker

# Start Docker Desktop
open -a Docker

# Enable Kubernetes in Docker Desktop:
# Docker Desktop → Settings → Kubernetes → Enable Kubernetes
```

### Verify Kubernetes

```bash
# Check Kubernetes is running
kubectl get nodes

# Should show a single node: docker-desktop
```

### Limitations

- Single node cluster (not suitable for multi-node testing)
- Limited resource isolation
- Some features may behave differently than production

## Option 3: Using VMware Fusion (Most Similar to Production)

VMware Fusion provides the closest match to your production VMware vSphere environment.

### Installation

```bash
# Install VMware Fusion (requires license)
# Download from: https://www.vmware.com/products/fusion.html

# Or use Homebrew Cask (if you have a license)
brew install --cask vmware-fusion
```

### Create VMs

1. **Download Ubuntu Server ISO**
   ```bash
   # Download Ubuntu 22.04 LTS Server ISO
   # https://ubuntu.com/download/server
   ```

2. **Create VM via VMware Fusion UI**
   - File → New
   - Select "Install from disc or image"
   - Choose Ubuntu ISO
   - Configure:
     - Name: `rancher-control`
     - CPUs: 2
     - Memory: 4GB
     - Disk: 40GB
   - Complete installation

3. **Create Additional VMs**
   - Clone VM for worker nodes
   - Create separate VMs for GitLab, Ansible control node

### Network Configuration

```bash
# Configure VM network in VMware Fusion
# Edit → Virtual Network Editor
# Set up NAT or Bridged networking
```

## Option 4: Using Rancher Desktop (Easiest for Rancher Testing)

Rancher Desktop is perfect for testing Rancher-specific features.

### Installation

```bash
# Install Rancher Desktop
brew install --cask rancher

# Start Rancher Desktop
open -a Rancher
```

### Features

- Built-in Kubernetes (k3s)
- Container management
- Rancher UI included
- Easy to reset and start fresh

### Setup

1. Launch Rancher Desktop
2. Wait for Kubernetes to start
3. Access Kubernetes:
   ```bash
   kubectl get nodes
   ```

## Recommended Setup for Interview Prep

### Minimal Setup (Quick Start)

```bash
# Use Docker Desktop with Kubernetes
# 1. Install Docker Desktop
brew install --cask docker

# 2. Enable Kubernetes in Docker Desktop settings

# 3. Install required tools
brew install kubectl helm terraform ansible

# 4. Clone this repository
git clone <repo-url>
cd onprep-Kub-observ-cicd-sre-readiness

# 5. Deploy to local Kubernetes
kubectl apply -f kubernetes/
```

### Full Setup (Production-like)

```bash
# Use Multipass for VMs
# 1. Install Multipass
brew install multipass

# 2. Create VMs (see Option 1)

# 3. Use Ansible to configure VMs
cd ansible
ansible-playbook -i inventory/local.yml playbooks/setup-local-cluster.yml

# 4. Deploy Rancher
kubectl apply -f kubernetes/rancher/

# 5. Access Rancher UI and create cluster
```

## Local Development Workflow

### 1. Infrastructure Setup

```bash
# For local testing, skip Terraform VMware provisioning
# Instead, use Multipass or Docker Desktop

# If using Multipass:
./scripts/setup-local-infra.sh

# If using Docker Desktop:
# Kubernetes is already running
```

### 2. Deploy Platform Services

```bash
# Deploy to local Kubernetes
kubectl create namespace keycloak
kubectl apply -f kubernetes/keycloak/

kubectl create namespace vault
kubectl apply -f kubernetes/vault/

kubectl create namespace monitoring
kubectl apply -f observability/
```

### 3. Test GitLab CI/CD Locally

```bash
# Option A: Use GitLab Runner locally
gitlab-runner exec docker test

# Option B: Use GitHub Actions (if using GitHub)
# Configure workflows in .github/workflows/

# Option C: Use local GitLab instance
docker run -d --name gitlab \
  -p 80:80 -p 443:443 \
  gitlab/gitlab-ce:latest
```

### 4. Test Ansible Playbooks

```bash
# Create local inventory
cat > ansible/inventory/local.yml <<EOF
all:
  hosts:
    localhost:
      ansible_connection: local
EOF

# Run playbooks locally
ansible-playbook -i ansible/inventory/local.yml ansible/playbooks/base-setup.yml
```

## Resource Requirements

### Minimal Setup
- **RAM**: 8GB
- **CPU**: 4 cores
- **Disk**: 50GB
- **Tools**: Docker Desktop, kubectl

### Recommended Setup
- **RAM**: 16GB
- **CPU**: 8 cores
- **Disk**: 100GB
- **Tools**: Multipass, Docker Desktop, kubectl, helm

### Full Setup (Production-like)
- **RAM**: 32GB
- **CPU**: 8+ cores
- **Disk**: 200GB+
- **Tools**: VMware Fusion, Multipass, all tools

## Troubleshooting

### Issue: Out of Memory

```bash
# Check memory usage
docker stats

# Reduce resource allocation
# Docker Desktop → Settings → Resources → Memory
# Set to 8GB or less
```

### Issue: Kubernetes Not Starting

```bash
# Reset Kubernetes in Docker Desktop
# Docker Desktop → Troubleshoot → Reset to factory defaults

# Or reset kubectl config
rm ~/.kube/config
```

### Issue: VM Networking Problems

```bash
# Multipass: Check network
multipass info k8s-control

# VMware Fusion: Check network adapter
# VM → Settings → Network Adapter
```

### Issue: Port Conflicts

```bash
# Check what's using a port
lsof -i :8080

# Kill process or change port in configuration
```

## Local Testing Checklist

- [ ] Kubernetes cluster running
- [ ] kubectl configured and working
- [ ] Helm installed
- [ ] Docker images building locally
- [ ] Ansible playbooks tested
- [ ] GitLab CI/CD pipelines tested
- [ ] Observability stack deployed
- [ ] Sample applications deployed
- [ ] Monitoring dashboards accessible
- [ ] Logs collecting properly

## Limitations of Local Setup

1. **Single Node**: Most local setups are single-node (except Multipass)
2. **Resource Constraints**: Limited CPU/RAM compared to production
3. **Network Differences**: Local networking differs from production
4. **Storage**: Local storage may behave differently
5. **VMware Features**: Can't test all VMware-specific features locally

## Next Steps

1. **Practice Deployments**: Deploy all components locally
2. **Test Scenarios**: Practice common operational tasks
3. **Learn Tools**: Familiarize yourself with all tools
4. **Document Issues**: Note any problems and solutions
5. **Prepare Demo**: Create a demo environment for interviews

## Useful Commands

```bash
# Clean up local environment
docker system prune -a
multipass delete --all
multipass purge

# Reset Kubernetes
kubectl delete --all pods --all-namespaces
kubectl delete --all deployments --all-namespaces

# View resources
kubectl get all --all-namespaces
docker ps -a
multipass list
```

## Additional Resources

- [Multipass Documentation](https://multipass.run/docs)
- [Docker Desktop Documentation](https://docs.docker.com/desktop/)
- [Rancher Desktop Documentation](https://docs.rancherdesktop.io/)
- [VMware Fusion Documentation](https://docs.vmware.com/en/VMware-Fusion/)

## Quick Start Script

Save this as `scripts/setup-macbook.sh`:

```bash
#!/bin/bash
set -e

echo "Setting up MacBook for SRE interview prep..."

# Install Homebrew if not installed
if ! command -v brew &> /dev/null; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Install required tools
echo "Installing tools..."
brew install kubectl helm terraform ansible docker multipass

# Install Docker Desktop
echo "Installing Docker Desktop..."
brew install --cask docker

# Start Docker Desktop
echo "Starting Docker Desktop..."
open -a Docker

# Wait for Docker to start
echo "Waiting for Docker to start..."
sleep 30

# Enable Kubernetes in Docker Desktop (manual step)
echo "Please enable Kubernetes in Docker Desktop:"
echo "Docker Desktop → Settings → Kubernetes → Enable Kubernetes"
read -p "Press Enter when Kubernetes is enabled..."

# Verify setup
echo "Verifying setup..."
kubectl version --client
helm version
terraform version
ansible --version
docker --version
multipass version

echo "Setup complete!"
echo "Next steps:"
echo "1. Enable Kubernetes in Docker Desktop"
echo "2. Run: kubectl get nodes"
echo "3. Deploy components: kubectl apply -f kubernetes/"
```

Make it executable:
```bash
chmod +x scripts/setup-macbook.sh
./scripts/setup-macbook.sh
```
