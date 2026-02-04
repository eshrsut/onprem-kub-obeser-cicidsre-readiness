output "gitlab_vm_ip" {
  description = "IP address of GitLab VM"
  value       = vsphere_virtual_machine.gitlab.default_ip_address
}

output "rancher_vm_ip" {
  description = "IP address of Rancher VM"
  value       = vsphere_virtual_machine.rancher.default_ip_address
}

output "ansible_vm_ip" {
  description = "IP address of Ansible VM"
  value       = vsphere_virtual_machine.ansible.default_ip_address
}

output "k8s_control_ips" {
  description = "IP addresses of Kubernetes control plane nodes"
  value       = [for vm in vsphere_virtual_machine.k8s_control : vm.default_ip_address]
}

output "k8s_worker_ips" {
  description = "IP addresses of Kubernetes worker nodes"
  value       = [for vm in vsphere_virtual_machine.k8s_worker : vm.default_ip_address]
}

output "all_vm_ips" {
  description = "All VM IP addresses"
  value = {
    gitlab  = vsphere_virtual_machine.gitlab.default_ip_address
    rancher = vsphere_virtual_machine.rancher.default_ip_address
    ansible = vsphere_virtual_machine.ansible.default_ip_address
    k8s_control = [for vm in vsphere_virtual_machine.k8s_control : vm.default_ip_address]
    k8s_worker   = [for vm in vsphere_virtual_machine.k8s_worker : vm.default_ip_address]
  }
}

output "inventory_file" {
  description = "Ansible inventory file content"
  value = templatefile("${path.module}/templates/inventory.tpl", {
    gitlab_ip  = vsphere_virtual_machine.gitlab.default_ip_address
    rancher_ip = vsphere_virtual_machine.rancher.default_ip_address
    ansible_ip = vsphere_virtual_machine.ansible.default_ip_address
    k8s_control_ips = [for vm in vsphere_virtual_machine.k8s_control : vm.default_ip_address]
    k8s_worker_ips   = [for vm in vsphere_virtual_machine.k8s_worker : vm.default_ip_address]
  })
}
