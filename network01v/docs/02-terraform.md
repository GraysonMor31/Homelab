# Step 2: Create network01v with Terraform

Finish Step 1 first. Run in WSL from the repo root.

## 2.1 Check two values (read-only)
    ssh root@192.168.10.111 'hostname; ip -br addr show vmbr0'

Expect `pve01p` and 192.168.10.111 on `vmbr0`.

## 2.2 Pick the image
    curl -s https://repo.almalinux.org/almalinux/9/cloud/x86_64/images/CHECKSUM

    cd network01v/terraform
    cp terraform.tfvars.example terraform.tfvars

Put the dated `GenericCloud` (not `ext4`, not `latest`) file name and its SHA256
into `terraform.tfvars`.

## 2.3 Plan
Load the token as in step 1.4 (same shell), then:

    terraform init
    terraform fmt -check
    terraform validate
    terraform plan -out=network01v.tfplan

The plan should show **2 to add, 0 to change, 0 to destroy**.

## 2.4 Apply (only after you have read the plan)
    terraform apply network01v.tfplan

## 2.5 Check
With the key loaded in ssh-agent:

    ssh ansible@192.168.10.112 'cat /etc/almalinux-release; cloud-init status --wait'

Commit `.terraform.lock.hcl`. Never commit state, plan files or `terraform.tfvars`.
