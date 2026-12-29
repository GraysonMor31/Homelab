output "vm_id" {
  value = proxmox_virtual_environment_vm.this.vm_id
}

output "ssh_command" {
  value = "ssh ${var.vm_user}@${split("/", var.ip_cidr)[0]}"
}
