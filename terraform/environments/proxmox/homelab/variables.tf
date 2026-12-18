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

variable "cloud_init_password" {
  description = "The password created by cloud-init. Defaults to TF_VAR_cloud_init_password."
  type        = string
  default     = null
  sensitive   = true
}
