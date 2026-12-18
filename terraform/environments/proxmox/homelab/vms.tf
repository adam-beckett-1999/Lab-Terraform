locals {
  proxmox_vms = {
    "VM-DEB-DOCKER-01" = {
      name          = "VM-DEB-DOCKER-01"
      vm_id         = 210
      template_vmid = 1000
      node_name     = "LAB-PROXMOX-HV-01"
      cpu_cores     = 4
      cpu_sockets   = 2
      memory_mb     = 8192
      ipv4_address  = "dhcp"
      started       = false

      # Optional VM settings:
      # description        = "Docker host managed by Terraform"
      # tags               = ["terraform", "docker", "debian"]
      # on_boot            = true
      # agent_enabled      = true
      # network_bridge     = "vmbr0"
      # clone_datastore_id = "local-lvm"
      # clone_full         = true
      # clone_retries      = 3
    }
  }
}
