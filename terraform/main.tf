terraform {
  required_version = ">= 1.0"

  required_providers {
    vsphere = {
      source  = "hashicorp/vsphere"
      version = "~> 2.0"
    }
  }

  # Uncomment and configure for remote state
  # backend "s3" {
  #   bucket = "terraform-state-bucket"
  #   key    = "onprem-infra/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

provider "vsphere" {
  user                 = var.vsphere_user
  password             = var.vsphere_password
  vsphere_server       = var.vsphere_server
  allow_unverified_ssl = var.vsphere_allow_unverified_ssl
}

# Data sources
data "vsphere_datacenter" "dc" {
  name = var.datacenter
}

data "vsphere_datastore" "datastore" {
  name          = var.datastore
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_compute_cluster" "cluster" {
  name          = var.cluster
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_network" "network" {
  name          = var.network
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_virtual_machine" "template" {
  name          = var.vm_template
  datacenter_id = data.vsphere_datacenter.dc.id
}

# GitLab VM
resource "vsphere_virtual_machine" "gitlab" {
  name             = "${var.vm_prefix}-gitlab"
  resource_pool_id = data.vsphere_compute_cluster.cluster.resource_pool_id
  datastore_id     = data.vsphere_datastore.datastore.id
  folder           = var.vm_folder

  num_cpus               = var.gitlab_vm_cpu
  memory                 = var.gitlab_vm_memory
  guest_id               = data.vsphere_virtual_machine.template.guest_id
  scsi_type              = data.vsphere_virtual_machine.template.scsi_type
  firmware               = data.vsphere_virtual_machine.template.firmware
  scsi_bus_sharing       = data.vsphere_virtual_machine.template.scsi_bus_sharing
  scsi_controller_count  = data.vsphere_virtual_machine.template.scsi_controller_count

  network_interface {
    network_id   = data.vsphere_network.network.id
    adapter_type = data.vsphere_virtual_machine.template.network_interface_types[0]
  }

  disk {
    label            = "disk0"
    size             = var.gitlab_vm_disk
    eagerly_scrub    = false
    thin_provisioned = true
  }

  clone {
    template_uuid = data.vsphere_virtual_machine.template.id

    customize {
      linux_options {
        host_name = "${var.vm_prefix}-gitlab"
        domain    = var.vm_domain
      }

      network_interface {
        ipv4_address = var.gitlab_vm_ip
        ipv4_netmask = var.vm_netmask
      }

      ipv4_gateway    = var.vm_gateway
      dns_server_list = var.vm_dns_servers
    }
  }

  connection {
    type     = "ssh"
    user     = var.vm_ssh_user
    password = var.vm_ssh_password
    host     = var.gitlab_vm_ip
  }

  provisioner "remote-exec" {
    inline = [
      "sudo hostnamectl set-hostname ${var.vm_prefix}-gitlab",
      "echo '${var.gitlab_vm_ip} ${var.vm_prefix}-gitlab' | sudo tee -a /etc/hosts"
    ]
  }
}

# Rancher Management VM
resource "vsphere_virtual_machine" "rancher" {
  name             = "${var.vm_prefix}-rancher"
  resource_pool_id = data.vsphere_compute_cluster.cluster.resource_pool_id
  datastore_id     = data.vsphere_datastore.datastore.id
  folder           = var.vm_folder

  num_cpus               = var.rancher_vm_cpu
  memory                 = var.rancher_vm_memory
  guest_id               = data.vsphere_virtual_machine.template.guest_id
  scsi_type              = data.vsphere_virtual_machine.template.scsi_type
  firmware               = data.vsphere_virtual_machine.template.firmware
  scsi_bus_sharing       = data.vsphere_virtual_machine.template.scsi_bus_sharing
  scsi_controller_count  = data.vsphere_virtual_machine.template.scsi_controller_count

  network_interface {
    network_id   = data.vsphere_network.network.id
    adapter_type = data.vsphere_virtual_machine.template.network_interface_types[0]
  }

  disk {
    label            = "disk0"
    size             = var.rancher_vm_disk
    eagerly_scrub    = false
    thin_provisioned = true
  }

  clone {
    template_uuid = data.vsphere_virtual_machine.template.id

    customize {
      linux_options {
        host_name = "${var.vm_prefix}-rancher"
        domain    = var.vm_domain
      }

      network_interface {
        ipv4_address = var.rancher_vm_ip
        ipv4_netmask = var.vm_netmask
      }

      ipv4_gateway    = var.vm_gateway
      dns_server_list = var.vm_dns_servers
    }
  }

  connection {
    type     = "ssh"
    user     = var.vm_ssh_user
    password = var.vm_ssh_password
    host     = var.rancher_vm_ip
  }

  provisioner "remote-exec" {
    inline = [
      "sudo hostnamectl set-hostname ${var.vm_prefix}-rancher",
      "echo '${var.rancher_vm_ip} ${var.vm_prefix}-rancher' | sudo tee -a /etc/hosts"
    ]
  }
}

# Ansible Control VM
resource "vsphere_virtual_machine" "ansible" {
  name             = "${var.vm_prefix}-ansible"
  resource_pool_id = data.vsphere_compute_cluster.cluster.resource_pool_id
  datastore_id     = data.vsphere_datastore.datastore.id
  folder           = var.vm_folder

  num_cpus               = var.ansible_vm_cpu
  memory                 = var.ansible_vm_memory
  guest_id               = data.vsphere_virtual_machine.template.guest_id
  scsi_type              = data.vsphere_virtual_machine.template.scsi_type
  firmware               = data.vsphere_virtual_machine.template.firmware
  scsi_bus_sharing       = data.vsphere_virtual_machine.template.scsi_bus_sharing
  scsi_controller_count  = data.vsphere_virtual_machine.template.scsi_controller_count

  network_interface {
    network_id   = data.vsphere_network.network.id
    adapter_type = data.vsphere_virtual_machine.template.network_interface_types[0]
  }

  disk {
    label            = "disk0"
    size             = var.ansible_vm_disk
    eagerly_scrub    = false
    thin_provisioned = true
  }

  clone {
    template_uuid = data.vsphere_virtual_machine.template.id

    customize {
      linux_options {
        host_name = "${var.vm_prefix}-ansible"
        domain    = var.vm_domain
      }

      network_interface {
        ipv4_address = var.ansible_vm_ip
        ipv4_netmask = var.vm_netmask
      }

      ipv4_gateway    = var.vm_gateway
      dns_server_list = var.vm_dns_servers
    }
  }

  connection {
    type     = "ssh"
    user     = var.vm_ssh_user
    password = var.vm_ssh_password
    host     = var.ansible_vm_ip
  }

  provisioner "remote-exec" {
    inline = [
      "sudo hostnamectl set-hostname ${var.vm_prefix}-ansible",
      "echo '${var.ansible_vm_ip} ${var.vm_prefix}-ansible' | sudo tee -a /etc/hosts"
    ]
  }
}

# Kubernetes Control Plane Nodes
resource "vsphere_virtual_machine" "k8s_control" {
  count            = var.k8s_control_count
  name             = "${var.vm_prefix}-k8s-control-${count.index + 1}"
  resource_pool_id = data.vsphere_compute_cluster.cluster.resource_pool_id
  datastore_id     = data.vsphere_datastore.datastore.id
  folder           = var.vm_folder

  num_cpus               = var.k8s_control_cpu
  memory                 = var.k8s_control_memory
  guest_id               = data.vsphere_virtual_machine.template.guest_id
  scsi_type              = data.vsphere_virtual_machine.template.scsi_type
  firmware               = data.vsphere_virtual_machine.template.firmware
  scsi_bus_sharing       = data.vsphere_virtual_machine.template.scsi_bus_sharing
  scsi_controller_count  = data.vsphere_virtual_machine.template.scsi_controller_count

  network_interface {
    network_id   = data.vsphere_network.network.id
    adapter_type = data.vsphere_virtual_machine.template.network_interface_types[0]
  }

  disk {
    label            = "disk0"
    size             = var.k8s_control_disk
    eagerly_scrub    = false
    thin_provisioned = true
  }

  clone {
    template_uuid = data.vsphere_virtual_machine.template.id

    customize {
      linux_options {
        host_name = "${var.vm_prefix}-k8s-control-${count.index + 1}"
        domain    = var.vm_domain
      }

      network_interface {
        ipv4_address = var.k8s_control_ips[count.index]
        ipv4_netmask = var.vm_netmask
      }

      ipv4_gateway    = var.vm_gateway
      dns_server_list = var.vm_dns_servers
    }
  }
}

# Kubernetes Worker Nodes
resource "vsphere_virtual_machine" "k8s_worker" {
  count            = var.k8s_worker_count
  name             = "${var.vm_prefix}-k8s-worker-${count.index + 1}"
  resource_pool_id = data.vsphere_compute_cluster.cluster.resource_pool_id
  datastore_id     = data.vsphere_datastore.datastore.id
  folder           = var.vm_folder

  num_cpus               = var.k8s_worker_cpu
  memory                 = var.k8s_worker_memory
  guest_id               = data.vsphere_virtual_machine.template.guest_id
  scsi_type              = data.vsphere_virtual_machine.template.scsi_type
  firmware               = data.vsphere_virtual_machine.template.firmware
  scsi_bus_sharing       = data.vsphere_virtual_machine.template.scsi_bus_sharing
  scsi_controller_count  = data.vsphere_virtual_machine.template.scsi_controller_count

  network_interface {
    network_id   = data.vsphere_network.network.id
    adapter_type = data.vsphere_virtual_machine.template.network_interface_types[0]
  }

  disk {
    label            = "disk0"
    size             = var.k8s_worker_disk
    eagerly_scrub    = false
    thin_provisioned = true
  }

  clone {
    template_uuid = data.vsphere_virtual_machine.template.id

    customize {
      linux_options {
        host_name = "${var.vm_prefix}-k8s-worker-${count.index + 1}"
        domain    = var.vm_domain
      }

      network_interface {
        ipv4_address = var.k8s_worker_ips[count.index]
        ipv4_netmask = var.vm_netmask
      }

      ipv4_gateway    = var.vm_gateway
      dns_server_list = var.vm_dns_servers
    }
  }
}
