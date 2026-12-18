locals {
  proxmox_vms = {
    "VM-DEB-DOCKER-01" = {
      name          = "VM-DEB-DOCKER-01"
      description   = "Docker Swarm Node (01)"
      tags          = ["docker", "debian-13", "cloud-init"]
      vm_id         = 210
      template_vmid = 1000
      node_name     = "LAB-PROXMOX-HV-01"
      cpu_cores     = 4
      cpu_sockets   = 2
      memory_mb     = 8192
      network_bridge = "vmbr0"
      ipv4_address  = "dhcp"
      started       = false
      on_boot       = true
      datastore_id  = "local-zfs"
      agent_enabled = true
      clone_full    = true
      clone_retries = 3
    }
  }
}
