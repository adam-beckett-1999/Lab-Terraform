data "proxmox_version" "current" {}

locals {
  existing_vms = {
    for name, vm in local.proxmox_vms :
    name => "${vm.node_name}/${vm.vm_id}"
    if anytrue([
      for existing in data.proxmox_virtual_environment_vms.current.vms :
      existing.node_name == vm.node_name && existing.vm_id == vm.vm_id
    ])
  }
}

data "proxmox_virtual_environment_vms" "current" {}

data "external" "clear_smbios" {
  program = ["python3", "${path.module}/scripts/clear_smbios.py"]

  query = {
    endpoint  = var.proxmox_endpoint
    insecure  = tostring(var.proxmox_insecure)
    api_token = coalesce(var.proxmox_api_token, "")
    vms = jsonencode([
      for vm in local.proxmox_vms : {
        node_name = vm.node_name
        vm_id     = vm.vm_id
      }
    ])
  }
}

module "proxmox_vms" {
  for_each = local.proxmox_vms

  source = "../../../modules/proxmox_vm"

  depends_on = [data.external.clear_smbios]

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
  disk_size_gb            = try(each.value.disk_size_gb, null)
  clone_enabled           = !contains(keys(local.existing_vms), each.key)
  cloud_init_datastore_id = try(each.value.cloud_init_datastore_id, null)
  ipv4_gateway            = try(each.value.ipv4_gateway, null)
  cloud_init_dns_domain   = try(each.value.cloud_init_dns_domain, null)
  cloud_init_dns_servers  = try(each.value.cloud_init_dns_servers, null)
  cloud_init_username     = try(each.value.cloud_init_username, null)
  cloud_init_password     = var.cloud_init_password
  cloud_init_ssh_keys     = try(each.value.cloud_init_ssh_keys, null)
  cloud_init_upgrade      = try(each.value.cloud_init_upgrade, null)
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
