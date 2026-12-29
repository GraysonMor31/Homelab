# Build dc01v (Windows Server 2025 Core, 192.168.10.222, pve02p)

Run in WSL from `dc01v` unless stated. This installs Windows only; AD DS and DNS
come in the next step.

## 1. Checks
    ssh root@192.168.10.121 'hostname; pvesm status'
    ping -c 3 192.168.10.222

Expect `pve02p`, `local` and `local-zfs`, and NO ping reply.

## 2. Media
Download the Server 2025 evaluation ISO (64-bit, English) from the Microsoft
Evaluation Center, then copy it to pve02p:

    scp /path/to/server2025.iso root@192.168.10.121:/var/lib/vz/template/iso/

Download VirtIO drivers and the ISO tool in WSL:

    curl -L -o ~/Downloads/virtio-win.iso https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/virtio-win.iso
    sudo pacman -S --needed libisoburn

## 3. Build the answer ISO
    cp .env.example .env

Set ADMIN_PASSWORD in `.env` with an editor, then:

    python3 unattend/build_iso.py ~/Downloads/virtio-win.iso
    scp unattend/build/unattend.iso root@192.168.10.121:/var/lib/vz/template/iso/dc01v-unattend.iso

## 4. Create the VM (stays powered off)
    cd terraform
    cp terraform.tfvars.example terraform.tfvars

Edit `vm_id` and `windows_iso`, load the API token, then:

    terraform init
    terraform validate
    terraform plan -out=dc01v.tfplan
    terraform apply dc01v.tfplan

## 5. Attach the answer ISO and install (replace VMID)
    ssh root@192.168.10.121 'qm set VMID --ide0 local:iso/dc01v-unattend.iso,media=cdrom && qm start VMID'

Open the VM console right away and press a key at "Press any key to boot from
CD or DVD". The disk is wiped and Windows installs on its own.

## 6. Verify
    ssh Administrator@192.168.10.222 'hostname; Get-Content C:\Windows\Temp\setup.log -Tail 15'

## 7. Clean up
    ssh Administrator@192.168.10.222 'Stop-Computer -Force'
    ssh root@192.168.10.121 'qm status VMID'

Once it says stopped:

    ssh root@192.168.10.121 'qm set VMID --delete ide0 && rm /var/lib/vz/template/iso/dc01v-unattend.iso'
    rm ../unattend/build/unattend.iso

Set `installed = true` in `terraform.tfvars`, then plan and apply. It should
change 1 resource (no replacement), eject the Windows ISO and start the VM.
