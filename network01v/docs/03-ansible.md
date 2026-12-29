 # Step 3: Docker on network01v

Run in WSL from `network01v/ansible`, with the Ansible key in ssh-agent.
There is no `ansible.cfg` on purpose: Ansible ignores one in a world-writable
directory, which Windows drives under `/mnt` often are.

## 3.1 Check the connection
    ansible -i inventory.ini network -m ansible.builtin.ping

## 3.2 Run the playbook
    ansible-playbook -i inventory.ini docker.yml --syntax-check
    ansible-playbook -i inventory.ini docker.yml

To also update all OS packages, add `-e os_upgrade=true`. It does not reboot;
reboot yourself afterwards if the kernel was updated.

Run it a second time: it should report `changed=0`.

## 3.3 Turn on the guest agent (only after 3.2 succeeds)
In `../terraform/main.tf`, replace the `agent` block and its comment with:

    agent {
      enabled = true
    }
    reboot_after_update = false

Then, from `network01v/terraform` with the token loaded:

    terraform plan -out=agent.tfplan

Expect **0 to add, 1 to change, 0 to destroy**. If it shows a replace, stop.

    terraform apply agent.tfplan

The new device needs a full power cycle (a reboot inside the VM is not enough).
Replace VMID with `terraform output -raw vm_id`:

    ssh ansible@192.168.10.112 'sudo poweroff'
    ssh root@192.168.10.111 'qm status VMID'
    ssh root@192.168.10.111 'qm start VMID'
    ssh root@192.168.10.111 'qm agent VMID ping && echo agent-ok'

Wait for `status: stopped` before `qm start`, and for the VM to boot before the ping.
