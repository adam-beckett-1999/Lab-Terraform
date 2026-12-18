locals {
  proxmox_vms = {
    "VM-DEB-DOCKER-01" = {
      name                    = "VM-DEB-DOCKER-01"
      description             = "Docker Swarm Node (01)"
      tags                    = ["docker", "debian-13", "cloud-init"]
      vm_id                   = 210
      template_vmid           = 1000
      node_name               = "PVE-CORE-NODE-01"
      cpu_cores               = 4
      cpu_sockets             = 2
      memory_mb               = 8192
      network_bridge          = "vmbr0"
      ipv4_address            = "dhcp"
      started                 = false
      on_boot                 = true
      datastore_id            = "local-zfs"
      cloud_init_datastore_id = "local-zfs"
      smbios_family           = "ProxmoxVE"
      smbios_manufacturer     = "Proxmox"
      smbios_product          = "PveQemuManagement"
      smbios_serial           = "PVE26121816181924"
      smbios_version          = "v1"
      # ipv4_gateway            = "10.0.20.1"
      # cloud_init_dns_domain   = "example.internal"
      # cloud_init_dns_servers  = ["10.0.20.1", "1.1.1.1"]
      # cloud_init_username     = "debian"
      # cloud_init_ssh_keys     = ["ssh-ed25519 AAAA..."]
      # cloud_init_upgrade      = true
      agent_enabled = true
      clone_full    = true
      clone_retries = 3
    }
  }
}
