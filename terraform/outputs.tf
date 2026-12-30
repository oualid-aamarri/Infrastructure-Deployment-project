output "local_vm_names" {
  value = libvirt_domain.vm_local[*].name
}

output "remote_vm_names" {
  value = libvirt_domain.vm_remote[*].name
}

output "local_vm_ips" {
  description = "IP addresses of local vms"
  value       = libvirt_domain.vm_local[*].network_interface[0].addresses
}

output "remote_vm_ips" {
  description = "IP addresses of remote vms"
  value       = libvirt_domain.vm_remote[*].network_interface[0].addresses
}
