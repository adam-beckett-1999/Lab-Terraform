variable "proxmox_endpoint" {
  description = "The Proxmox VE API endpoint, including the scheme and port."
  type        = string

  validation {
    condition     = can(regex("^https://", var.proxmox_endpoint))
    error_message = "The Proxmox endpoint must use HTTPS."
  }
}

variable "proxmox_api_token" {
  description = "A Proxmox API token in user@realm!token-id=secret format. Defaults to PROXMOX_VE_API_TOKEN."
  type        = string
  default     = null
  sensitive   = true
}

variable "proxmox_insecure" {
  description = "Whether to skip TLS certificate verification. Use only for a self-signed development endpoint."
  type        = bool
  default     = false
}

variable "proxmox_vms" {
  description = "VMs to clone from existing Proxmox templates."
  type = map(object({
    name               = string
    vm_id              = number
    template_vmid      = number
    node_name          = string
    cpu_cores          = number
    cpu_sockets        = number
    memory_mb          = number
    ipv4_address       = optional(string, "dhcp")
    started            = optional(bool, false)
    description        = optional(string)
    tags               = optional(list(string))
    on_boot            = optional(bool)
    agent_enabled      = optional(bool)
    network_bridge     = optional(string)
    clone_datastore_id = optional(string)
    clone_full         = optional(bool, true)
    clone_retries      = optional(number, 3)
  }))
  default = {}

  validation {
    condition = alltrue([
      for vm in values(var.proxmox_vms) :
      vm.vm_id > 0 &&
      vm.template_vmid > 0 &&
      vm.cpu_cores > 0 &&
      vm.cpu_sockets > 0 &&
      vm.memory_mb > 0
    ])
    error_message = "VMIDs, template VMIDs, CPU counts, and memory must be greater than zero."
  }

  validation {
    condition = alltrue([
      for vm in values(var.proxmox_vms) :
      vm.clone_retries >= 0
    ])
    error_message = "Clone retry counts cannot be negative."
  }
}
