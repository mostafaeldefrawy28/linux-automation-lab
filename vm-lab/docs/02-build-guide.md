# 02 — Build Guide

## Phase A: host preparation

1. Install VirtualBox and Vagrant.
2. Confirm hardware virtualisation is enabled in BIOS/UEFI.
3. Clone or extract this repository.
4. Generate a lab-only SSH key.

```bash
bash scripts/generate-lab-key.sh
# Windows PowerShell alternative:
# powershell -ExecutionPolicy Bypass -File scripts/generate-lab-key.ps1
```

Never commit `.lab-keys/`; it is excluded by `.gitignore`.

## Phase B: create the virtual machines

```bash
vagrant up --provider=virtualbox
vagrant status
```

Expected state: `control`, `web1`, and `web2` are running.

Check each node:

```bash
vagrant ssh control -c "hostname; ip -br address"
vagrant ssh web1 -c "hostname; ip -br address"
vagrant ssh web2 -c "hostname; ip -br address"
```

## Phase C: verify SSH and Ansible

```bash
vagrant ssh control
cd /vagrant/ansible
ansible --version
ansible-inventory --graph
ansible lab -m ping
```

## Phase D: configure the nodes

```bash
ansible-playbook --syntax-check playbooks/site.yml
ansible-playbook playbooks/site.yml
```

The playbook creates users/groups and permissions, deploys a systemd-managed Python health API, configures Nginx, and enables UFW.

## Phase E: validate

```bash
bash /vagrant/scripts/verify-lab.sh
```

From the host browser, visit `http://127.0.0.1:8081` and `http://127.0.0.1:8082`.

## Phase F: prove idempotence

```bash
ansible-playbook playbooks/site.yml
```

Record the final recap. The target result is no unnecessary changes on the second run.

## Clean-up

```bash
exit
vagrant halt
# Full reset:
vagrant destroy -f
```
