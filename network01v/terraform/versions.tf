terraform {
  required_version = ">= 1.9"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.127.0"
    }
  }
}

# The API token is read from the PROXMOX_VE_API_TOKEN environment variable.
provider "proxmox" {
  endpoint = var.proxmox_endpoint
}
