variable "proxmox_endpoint" {
  type    = string
  default = "https://192.168.10.111:8006/"
}

variable "node_name" {
  type    = string
  default = "pve01p"
}

variable "image_url" {
  description = "Dated (not -latest) AlmaLinux 9 GenericCloud qcow2 URL"
  type        = string
}

variable "image_sha256" {
  description = "SHA256 of that exact file, from AlmaLinux's CHECKSUM file"
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{64}$", var.image_sha256))
    error_message = "image_sha256 must be 64 lowercase hex characters."
  }
}

variable "vm_name" {
  type    = string
  default = "network01v"
}

variable "vm_id" {
  description = "Proxmox VM ID, unique across the cluster. null lets Proxmox pick."
  type        = number

  validation {
    condition     = var.vm_id == null ? true : var.vm_id >= 100 && var.vm_id <= 999999999
    error_message = "vm_id must be between 100 and 999999999."
  }
}

variable "cores" {
  type    = number
  default = 4
}

variable "memory_mb" {
  type    = number
  default = 8192
}

variable "disk_gb" {
  type    = number
  default = 60
}

variable "bridge" {
  type    = string
  default = "vmbr0"
}

variable "ip_cidr" {
  type    = string
  default = "192.168.10.112/24"
}

variable "gateway" {
  type    = string
  default = "192.168.10.1"
}

variable "dns_servers" {
  type    = list(string)
  default = ["1.1.1.1"]
}

variable "vm_user" {
  description = "User cloud-init creates for Ansible"
  type        = string
  default     = "ansible"
}

variable "ssh_public_key_file" {
  type    = string
  default = "~/.ssh/ansible_homelab.pub"
}
