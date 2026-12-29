resource "proxmox_virtual_environment_vm" "dc" {
  name      = "dc01v"
  vm_id     = var.vm_id
  node_name = var.node_name

  # Created stopped, so the answer ISO can be attached before the first boot.
  started         = var.installed
  on_boot         = var.installed
  stop_on_destroy = true

  agent {
    enabled = var.installed
  }

  bios          = "ovmf"
  machine       = "q35"
  scsi_hardware = "virtio-scsi-single"
  boot_order    = ["scsi0", "ide2"]

  operating_system {
    type = "win11" # also the Proxmox type for Server 2025
  }

  cpu {
    cores = 4
    type  = "x86-64-v2-AES"
  }

  memory {
    dedicated = 8192
  }

  efi_disk {
    datastore_id      = "local-zfs"
    type              = "4m"
    pre_enrolled_keys = true
  }

  tpm_state {
    datastore_id = "local-zfs"
    version      = "v2.0"
  }

  disk {
    datastore_id = "local-zfs"
    interface    = "scsi0"
    size         = 80
    iothread     = true
    discard      = "on"
  }

  cdrom {
    file_id   = var.installed ? "none" : var.windows_iso
    interface = "ide2"
  }

  network_device {
    bridge = "vmbr0" # untagged: VLAN 10
  }
}
