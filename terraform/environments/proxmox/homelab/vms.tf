locals {
  proxmox_vms = {
    # "EXAMPLE-VM" = {
      # name                    = "EXAMPLE-VM"
      # description             = "description"
      # tags                    = ["tag1", "tag2", "tag3"]
      # vm_id                   = 210
      # template_vmid           = 1000
      # node_name               = "PROXMOX-NODE"
      # cpu_cores               = 4
      # cpu_sockets             = 2
      # memory_mb               = 8192
      # network_bridge          = "vmbr0"
      # ipv4_address            = "dhcp"
      # started                 = false
      # on_boot                 = true
      # datastore_id            = "local-zfs"
      # disk_size_gb            = 50
      # cloud_init_datastore_id = "local-zfs"
      # ipv4_gateway            = "10.0.20.1"
      # cloud_init_dns_domain   = "example.internal"
      # cloud_init_dns_servers  = ["10.0.20.1", "1.1.1.1"]
      # cloud_init_username     = "debian"
      # cloud_init_ssh_keys     = ["ssh-ed25519 AAAA..."]
      # cloud_init_upgrade      = true
      # agent_enabled           = true
      # clone_full              = true
      # clone_retries           = 3
    # }
  }
}
