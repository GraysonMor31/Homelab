resource "proxmox_download_file" "almalinux9" {
  node_name    = var.node_name
  datastore_id = "local"
  content_type = "import"
  url          = var.image_url
  file_name    = basename(var.image_url)

  checksum           = var.image_sha256
  checksum_algorithm = "sha256"
  overwrite          = false
}

resource "proxmox_virtual_environment_vm" "this" {
  name      = var.vm_name
  vm_id     = var.vm_id
  node_name = var.node_name
  on_boot   = true
  started   = true

  # Turned on later, after Ansible installs and starts qemu-guest-agent.
  agent {
    enabled = false
  }
  stop_on_destroy = true

  cpu {
    cores = var.cores
    type  = "x86-64-v2-AES" # AlmaLinux 9 will not boot on the qemu64 default
  }

  memory {
    dedicated = var.memory_mb
  }

  operating_system {
    type = "l26"
  }

  scsi_hardware = "virtio-scsi-single"

  disk {
    datastore_id = "local-zfs"
    interface    = "scsi0"
    import_from  = proxmox_download_file.almalinux9.id
    size         = var.disk_gb
    iothread     = true
    discard      = "on"
  }

  network_device {
    bridge = var.bridge # untagged: VLAN 10
  }

  serial_device {}

  initialization {
    datastore_id = "local-zfs"

    ip_config {
      ipv4 {
        address = var.ip_cidr
        gateway = var.gateway
      }
    }

    dns {
      servers = var.dns_servers
    }

    user_account {
      username = var.vm_user
      keys     = [trimspace(file(pathexpand(var.ssh_public_key_file)))]
    }
  }
}
