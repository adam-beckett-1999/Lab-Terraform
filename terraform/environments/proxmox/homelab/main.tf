data "proxmox_version" "current" {}

module "proxmox_vms" {
  for_each = var.proxmox_vms

  source = "../../../modules/proxmox_vm"

  name               = each.value.name
  vm_id              = each.value.vm_id
  template_vmid      = each.value.template_vmid
  node_name          = each.value.node_name
  cpu_cores          = each.value.cpu_cores
  cpu_sockets        = each.value.cpu_sockets
  memory_mb          = each.value.memory_mb
  ipv4_address       = each.value.ipv4_address
  started            = each.value.started
  description        = each.value.description
  tags               = each.value.tags
  on_boot            = each.value.on_boot
  agent_enabled      = each.value.agent_enabled
  network_bridge     = each.value.network_bridge
  clone_datastore_id = each.value.clone_datastore_id
  clone_full         = each.value.clone_full
  clone_retries      = each.value.clone_retries
}

output "proxmox_version" {
  description = "The Proxmox VE version reported by the configured endpoint."
  value = {
    release       = data.proxmox_version.current.release
    repository_id = data.proxmox_version.current.repository_id
    version       = data.proxmox_version.current.version
  }
}

output "proxmox_vms" {
  description = "VMIDs and guest IPv4 addresses for the managed VMs."
  value = {
    for name, vm in module.proxmox_vms : name => {
      vm_id          = vm.vm_id
      ipv4_addresses = vm.ipv4_addresses
    }
  }
}
