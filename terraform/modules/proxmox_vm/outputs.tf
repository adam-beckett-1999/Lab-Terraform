output "vm_id" {
  description = "The VMID of the created VM."
  value       = proxmox_virtual_environment_vm.this.vm_id
}

output "ipv4_addresses" {
  description = "IPv4 addresses reported by the guest agent."
  value       = proxmox_virtual_environment_vm.this.ipv4_addresses
}
