#!/bin/bash
# Initial setup script for the SRE infrastructure project

set -e

echo "=== SRE Infrastructure Setup ==="
echo ""

# Check prerequisites
echo "Checking prerequisites..."

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "ERROR: kubectl is not installed"
    echo "Install kubectl: https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

# Check if helm is installed
if ! command -v helm &> /dev/null; then
    echo "ERROR: helm is not installed"
    echo "Install Helm: https://helm.sh/docs/intro/install/"
    exit 1
fi

# Check if terraform is installed
if ! command -v terraform &> /dev/null; then
    echo "WARNING: terraform is not installed"
    echo "Install Terraform: https://www.terraform.io/downloads"
fi

# Check if ansible is installed
if ! command -v ansible &> /dev/null; then
    echo "WARNING: ansible is not installed"
    echo "Install Ansible: https://docs.ansible.com/ansible/latest/installation_guide/"
fi

echo "✓ Prerequisites check complete"
echo ""

# Create necessary directories
echo "Creating directories..."
mkdir -p logs
mkdir -p backups
mkdir -p scripts/tmp
echo "✓ Directories created"
echo ""

# Set up Git hooks (optional)
if [ -d ".git" ]; then
    echo "Setting up Git hooks..."
    cat > .git/hooks/pre-commit << 'EOF'
#!/bin/bash
# Pre-commit hook for validation

# Run Terraform validate
if [ -d "terraform" ]; then
    cd terraform
    terraform init -backend=false
    terraform validate
    cd ..
fi

# Run Ansible syntax check
if [ -d "ansible" ]; then
    ansible-playbook --syntax-check ansible/playbooks/*.yml
fi
EOF
    chmod +x .git/hooks/pre-commit
    echo "✓ Git hooks configured"
    echo ""
fi

# Create .env.example if it doesn't exist
if [ ! -f ".env.example" ]; then
    echo "Creating .env.example..."
    cat > .env.example << 'EOF'
# vSphere Configuration
VSPHERE_SERVER=your-vcenter.example.com
VSPHERE_USER=administrator@vsphere.local
VSPHERE_PASSWORD=your-password

# Kubernetes Configuration
KUBECONFIG_PATH=~/.kube/config

# GitLab Configuration
GITLAB_URL=https://gitlab.example.com
GITLAB_TOKEN=your-token

# Rancher Configuration
RANCHER_URL=https://rancher.example.com
RANCHER_TOKEN=your-token
EOF
    echo "✓ .env.example created"
    echo ""
fi

echo "=== Setup Complete ==="
echo ""
echo "Next steps:"
echo "1. Copy terraform/terraform.tfvars.example to terraform/terraform.tfvars"
echo "2. Edit terraform/terraform.tfvars with your values"
echo "3. Copy ansible/inventory/production.example.yml to ansible/inventory/production.yml"
echo "4. Edit ansible/inventory/production.yml with your VM IPs"
echo "5. Review and update configuration files as needed"
echo ""
echo "For local testing on MacBook, see MACBOOK_SETUP.md"
