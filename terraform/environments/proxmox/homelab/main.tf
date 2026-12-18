data "proxmox_version" "current" {}

module "proxmox_vms" {
  for_each = local.proxmox_vms

  source = "../../../modules/proxmox_vm"

  name                    = each.value.name
  vm_id                   = each.value.vm_id
  template_vmid           = each.value.template_vmid
  node_name               = each.value.node_name
  cpu_cores               = each.value.cpu_cores
  cpu_sockets             = each.value.cpu_sockets
  memory_mb               = each.value.memory_mb
  ipv4_address            = each.value.ipv4_address
  started                 = each.value.started
  description             = try(each.value.description, null)
  tags                    = try(each.value.tags, null)
  on_boot                 = try(each.value.on_boot, null)
  agent_enabled           = try(each.value.agent_enabled, null)
  network_bridge          = try(each.value.network_bridge, null)
  datastore_id            = try(each.value.datastore_id, null)
  cloud_init_datastore_id = try(each.value.cloud_init_datastore_id, null)
  ipv4_gateway            = try(each.value.ipv4_gateway, null)
  cloud_init_dns_domain   = try(each.value.cloud_init_dns_domain, null)
  cloud_init_dns_servers  = try(each.value.cloud_init_dns_servers, null)
  cloud_init_username     = try(each.value.cloud_init_username, null)
  cloud_init_password     = var.cloud_init_password
  cloud_init_ssh_keys     = try(each.value.cloud_init_ssh_keys, null)
  cloud_init_upgrade      = try(each.value.cloud_init_upgrade, null)
  smbios_family           = try(each.value.smbios_family, null)
  smbios_manufacturer     = try(each.value.smbios_manufacturer, null)
  smbios_product          = try(each.value.smbios_product, null)
  smbios_serial           = try(each.value.smbios_serial, null)
  smbios_sku              = try(each.value.smbios_sku, null)
  smbios_version          = try(each.value.smbios_version, null)
  clone_full              = try(each.value.clone_full, true)
  clone_retries           = try(each.value.clone_retries, 3)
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
