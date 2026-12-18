variable "name" {
  description = "The VM name."
  type        = string
}

variable "vm_id" {
  description = "The VMID for the clone."
  type        = number

  validation {
    condition     = var.vm_id > 0
    error_message = "The VMID must be greater than zero."
  }
}

variable "template_vmid" {
  description = "The VMID of the existing template to clone."
  type        = number

  validation {
    condition     = var.template_vmid > 0
    error_message = "The template VMID must be greater than zero."
  }
}

variable "node_name" {
  description = "The Proxmox node that will host the VM."
  type        = string
}

variable "cpu_cores" {
  description = "The number of CPU cores per socket."
  type        = number

  validation {
    condition     = var.cpu_cores > 0
    error_message = "The CPU core count must be greater than zero."
  }
}

variable "cpu_sockets" {
  description = "The number of CPU sockets."
  type        = number

  validation {
    condition     = var.cpu_sockets > 0
    error_message = "The CPU socket count must be greater than zero."
  }
}

variable "memory_mb" {
  description = "The amount of memory in MB."
  type        = number

  validation {
    condition     = var.memory_mb > 0
    error_message = "The memory amount must be greater than zero."
  }
}

variable "description" {
  description = "A description for the VM."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to the VM."
  type        = list(string)
  default     = null
}

variable "on_boot" {
  description = "Whether the VM starts when the Proxmox node boots."
  type        = bool
  default     = null
}

variable "agent_enabled" {
  description = "Whether the QEMU guest agent is enabled."
  type        = bool
  default     = null
}

variable "network_bridge" {
  description = "The Proxmox bridge to attach the VM network device to."
  type        = string
  default     = null
}

variable "datastore_id" {
  description = "The datastore to use for the cloned VM."
  type        = string
  default     = null
}

variable "cloud_init_datastore_id" {
  description = "The datastore to use for the cloud-init disk."
  type        = string
  default     = null
}

variable "clone_full" {
  description = "Whether to create a full clone instead of a linked clone."
  type        = bool
  default     = true
}

variable "clone_retries" {
  description = "The number of retries for Proxmox clone operations."
  type        = number
  default     = 3

  validation {
    condition     = var.clone_retries >= 0
    error_message = "The clone retry count cannot be negative."
  }
}

variable "ipv4_address" {
  description = "The IPv4 address with CIDR prefix, or dhcp."
  type        = string
  default     = "dhcp"

  validation {
    condition     = var.ipv4_address == "dhcp" || can(cidrhost(var.ipv4_address, 0))
    error_message = "The IPv4 address must be dhcp or a valid CIDR address."
  }
}

variable "ipv4_gateway" {
  description = "The IPv4 gateway for static cloud-init networking."
  type        = string
  default     = null
}

variable "cloud_init_dns_domain" {
  description = "The DNS search domain supplied by cloud-init."
  type        = string
  default     = null
}

variable "cloud_init_dns_servers" {
  description = "The DNS servers supplied by cloud-init."
  type        = list(string)
  default     = null
}

variable "cloud_init_username" {
  description = "The username created by cloud-init."
  type        = string
  default     = null
}

variable "cloud_init_password" {
  description = "The password created by cloud-init."
  type        = string
  default     = null
  sensitive   = true
}

variable "cloud_init_ssh_keys" {
  description = "SSH public keys added by cloud-init."
  type        = list(string)
  default     = null
}

variable "cloud_init_upgrade" {
  description = "Whether cloud-init upgrades packages on first boot."
  type        = bool
  default     = null
}

variable "smbios_family" {
  description = "The SMBIOS family value."
  type        = string
  default     = null
}

variable "smbios_manufacturer" {
  description = "The SMBIOS manufacturer value."
  type        = string
  default     = null
}

variable "smbios_product" {
  description = "The SMBIOS product value."
  type        = string
  default     = null
}

variable "smbios_serial" {
  description = "The SMBIOS serial value."
  type        = string
  default     = null
}

variable "smbios_sku" {
  description = "The SMBIOS SKU value."
  type        = string
  default     = null
}

variable "smbios_version" {
  description = "The SMBIOS version value."
  type        = string
  default     = null
}

variable "started" {
  description = "Whether the VM should be started after creation."
  type        = bool
  default     = false
}
