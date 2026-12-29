# Step 1: Prep

Target: `network01v` on `pve01p`, 192.168.10.112/24, AlmaLinux 9.
Commands run from WSL (CachyOS, zsh) unless stated. Nothing here creates a VM.

## 1.1 Check your tools
    terraform version
    ansible --version
    cat /etc/os-release

## 1.2 API token (already exists)
Using your existing token with the `PVEAdmin` role, plus `Sys.AccessNetwork` so
Terraform can download the AlmaLinux image (option B). 1.4 confirms the token has it.

## 1.3 Trust the Proxmox CA (avoids turning TLS checks off)
    ssh kgmt-adm@192.168.10.111 'cat /etc/pve/pve-root-ca.pem' > ~/pve-root-ca.pem

If `cat` is denied, run it with `sudo` on the node and copy the text over.

CachyOS (Arch-based):

    sudo trust anchor ~/pve-root-ca.pem

## 1.4 Load the token for this shell only and test it
    read -r 'ID?Token ID (user@realm!name): '
    read -rs 'S?Token secret: '; echo
    export PROXMOX_VE_API_TOKEN="$ID=$S"; unset S
    curl -sS -H "Authorization: PVEAPIToken=$PROXMOX_VE_API_TOKEN" https://192.168.10.111:8006/api2/json/access/permissions

Expected: JSON listing the token's privileges. An empty list means the token has
privilege separation on and no permissions of its own.

Also check that `Sys.AccessNetwork` appears under `/nodes/pve01p` (or a parent
path such as `/`). A permission on the `kgmt-adm` user alone does not reach a token
that belongs to another user, or one with privilege separation on.

## 1.5 Collect storage info (run on pve01p, read-only)
    sudo pvesm status
    sudo cat /etc/pve/storage.cfg
    sudo pvecm status

Step 2 needs these. The AlmaLinux image (downloaded by Terraform or by hand) needs
a file-based storage with the `import` content type. Do not change storage yet.

## 1.6 New SSH key for Ansible (run in WSL)
Choose a passphrase when asked, and save it in your password manager.

    mkdir -p ~/.ssh && chmod 700 ~/.ssh
    ssh-keygen -t ed25519 -a 100 -f ~/.ssh/ansible_homelab -C "ansible@homelab"

Load it into an agent (8 hour lifetime):

    [ -n "$SSH_AUTH_SOCK" ] || eval "$(ssh-agent -s)"
    ssh-add -t 8h ~/.ssh/ansible_homelab
    ssh-add -l

Terraform will put `~/.ssh/ansible_homelab.pub` on the VM through cloud-init.
The private key stays in WSL and never goes in this repo.

## Decisions for Step 2
| Setting | Value |
|---|---|
| VM | `network01v` on `pve01p` |
| OS | AlmaLinux 9 |
| Size | 4 vCPU, 8 GB RAM, 60 GB disk |
| IP / gateway / DNS | 192.168.10.112/24, 192.168.10.1, 1.1.1.1 (for now) |
