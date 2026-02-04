variable "vsphere_server" {
  description = "vSphere server address"
  type        = string
}

variable "vsphere_user" {
  description = "vSphere username"
  type        = string
}

variable "vsphere_password" {
  description = "vSphere password"
  type        = string
  sensitive   = true
}

variable "vsphere_allow_unverified_ssl" {
  description = "Allow unverified SSL certificates"
  type        = bool
  default     = false
}

variable "datacenter" {
  description = "Datacenter name"
  type        = string
}

variable "cluster" {
  description = "Cluster name"
  type        = string
}

variable "datastore" {
  description = "Datastore name"
  type        = string
}

variable "network" {
  description = "Network/VLAN name"
  type        = string
}

variable "vm_template" {
  description = "VM template name"
  type        = string
  default     = "ubuntu-22.04-template"
}

variable "vm_prefix" {
  description = "Prefix for VM names"
  type        = string
  default     = "sre-infra"
}

variable "vm_folder" {
  description = "VM folder path"
  type        = string
  default     = ""
}

variable "vm_domain" {
  description = "VM domain name"
  type        = string
  default     = "local"
}

variable "vm_netmask" {
  description = "Network netmask"
  type        = number
  default     = 24
}

variable "vm_gateway" {
  description = "Network gateway"
  type        = string
}

variable "vm_dns_servers" {
  description = "DNS servers"
  type        = list(string)
  default     = ["8.8.8.8", "8.8.4.4"]
}

variable "vm_ssh_user" {
  description = "SSH user for VM provisioning"
  type        = string
  default     = "ubuntu"
}

variable "vm_ssh_password" {
  description = "SSH password for VM provisioning"
  type        = string
  sensitive   = true
  default     = ""
}

# GitLab VM Configuration
variable "gitlab_vm_cpu" {
  description = "CPU cores for GitLab VM"
  type        = number
  default     = 4
}

variable "gitlab_vm_memory" {
  description = "Memory in MB for GitLab VM"
  type        = number
  default     = 8192
}

variable "gitlab_vm_disk" {
  description = "Disk size in GB for GitLab VM"
  type        = number
  default     = 100
}

variable "gitlab_vm_ip" {
  description = "IP address for GitLab VM"
  type        = string
}

# Rancher VM Configuration
variable "rancher_vm_cpu" {
  description = "CPU cores for Rancher VM"
  type        = number
  default     = 4
}

variable "rancher_vm_memory" {
  description = "Memory in MB for Rancher VM"
  type        = number
  default     = 8192
}

variable "rancher_vm_disk" {
  description = "Disk size in GB for Rancher VM"
  type        = number
  default     = 80
}

variable "rancher_vm_ip" {
  description = "IP address for Rancher VM"
  type        = string
}

# Ansible VM Configuration
variable "ansible_vm_cpu" {
  description = "CPU cores for Ansible VM"
  type        = number
  default     = 2
}

variable "ansible_vm_memory" {
  description = "Memory in MB for Ansible VM"
  type        = number
  default     = 4096
}

variable "ansible_vm_disk" {
  description = "Disk size in GB for Ansible VM"
  type        = number
  default     = 40
}

variable "ansible_vm_ip" {
  description = "IP address for Ansible VM"
  type        = string
}

# Kubernetes Control Plane Configuration
variable "k8s_control_count" {
  description = "Number of Kubernetes control plane nodes"
  type        = number
  default     = 3
}

variable "k8s_control_cpu" {
  description = "CPU cores for Kubernetes control plane nodes"
  type        = number
  default     = 4
}

variable "k8s_control_memory" {
  description = "Memory in MB for Kubernetes control plane nodes"
  type        = number
  default     = 8192
}

variable "k8s_control_disk" {
  description = "Disk size in GB for Kubernetes control plane nodes"
  type        = number
  default     = 100
}

variable "k8s_control_ips" {
  description = "IP addresses for Kubernetes control plane nodes"
  type        = list(string)
}

# Kubernetes Worker Configuration
variable "k8s_worker_count" {
  description = "Number of Kubernetes worker nodes"
  type        = number
  default     = 3
}

variable "k8s_worker_cpu" {
  description = "CPU cores for Kubernetes worker nodes"
  type        = number
  default     = 4
}

variable "k8s_worker_memory" {
  description = "Memory in MB for Kubernetes worker nodes"
  type        = number
  default     = 16384
}

variable "k8s_worker_disk" {
  description = "Disk size in GB for Kubernetes worker nodes"
  type        = number
  default     = 200
}

variable "k8s_worker_ips" {
  description = "IP addresses for Kubernetes worker nodes"
  type        = list(string)
}
