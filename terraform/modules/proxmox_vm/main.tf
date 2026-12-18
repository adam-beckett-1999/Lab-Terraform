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
    datastore_id = var.datastore_id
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

  dynamic "smbios" {
    for_each = (
      var.smbios_family == null &&
      var.smbios_manufacturer == null &&
      var.smbios_product == null &&
      var.smbios_serial == null &&
      var.smbios_sku == null &&
      var.smbios_version == null
    ) ? [] : [1]

    content {
      family       = var.smbios_family
      manufacturer = var.smbios_manufacturer
      product      = var.smbios_product
      serial       = var.smbios_serial
      sku          = var.smbios_sku
      version      = var.smbios_version
    }
  }

  initialization {
    datastore_id = var.cloud_init_datastore_id
    upgrade      = var.cloud_init_upgrade

    dynamic "dns" {
      for_each = var.cloud_init_dns_domain == null && var.cloud_init_dns_servers == null ? [] : [1]

      content {
        domain  = var.cloud_init_dns_domain
        servers = var.cloud_init_dns_servers
      }
    }

    ip_config {
      ipv4 {
        address = var.ipv4_address
        gateway = var.ipv4_gateway
      }
    }

    dynamic "user_account" {
      for_each = var.cloud_init_username == null && var.cloud_init_password == null && var.cloud_init_ssh_keys == null ? [] : [1]

      content {
        username = var.cloud_init_username
        password = var.cloud_init_password
        keys     = var.cloud_init_ssh_keys
      }
    }
  }
}
