import {
  for_each = local.existing_vms
  to       = module.proxmox_vms[each.key].proxmox_virtual_environment_vm.this
  id       = each.value
}
