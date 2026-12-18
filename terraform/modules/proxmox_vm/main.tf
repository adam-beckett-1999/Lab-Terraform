resource "proxmox_virtual_environment_vm" "this" {
  name            = var.name
  node_name       = var.node_name
  vm_id           = var.vm_id
  started         = var.started
  stop_on_destroy = true
  description     = var.description
  tags            = var.tags
  on_boot         = var.on_boot

  clone {
    vm_id        = var.template_vmid
    full         = var.clone_full
    retries      = var.clone_retries
    datastore_id = var.clone_datastore_id
  }

  cpu {
    cores   = var.cpu_cores
    sockets = var.cpu_sockets
    type    = "x86-64-v2-AES"
  }

  memory {
    dedicated = var.memory_mb
    floating  = var.memory_mb
  }

  dynamic "agent" {
    for_each = var.agent_enabled == null ? [] : [var.agent_enabled]

    content {
      enabled = agent.value
    }
  }

  dynamic "network_device" {
    for_each = var.network_bridge == null ? [] : [var.network_bridge]

    content {
      bridge = network_device.value
    }
  }

  initialization {
    ip_config {
      ipv4 {
        address = var.ipv4_address
      }
    }
  }
}
