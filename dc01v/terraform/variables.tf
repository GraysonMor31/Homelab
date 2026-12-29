variable "proxmox_endpoint" {
  type    = string
  default = "https://192.168.10.121:8006/"
}

variable "node_name" {
  type    = string
  default = "pve02p"
}

variable "vm_id" {
  description = "Proxmox VM ID, unique across the cluster"
  type        = number
}

variable "windows_iso" {
  description = "File ID of the Server 2025 eval ISO, e.g. local:iso/name.iso"
  type        = string
}

variable "installed" {
  description = "false while Windows installs; true afterwards (starts VM, agent on, ISO ejected)"
  type        = bool
  default     = false
}
