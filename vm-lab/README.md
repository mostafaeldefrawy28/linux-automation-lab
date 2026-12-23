# Linux VM & Ansible Administration Lab

[![CI](https://github.com/mostafaeldefrawy28/linux-vm-ansible-lab/actions/workflows/ci.yml/badge.svg)](https://github.com/mostafaeldefrawy28/linux-vm-ansible-lab/actions/workflows/ci.yml)

A reproducible Week 1 DevOps portfolio project covering:

- Multiple Ubuntu 24.04 LTS virtual machines
- Static private networking and hostname resolution
- SSH key authentication
- Linux users, groups, sudo, and filesystem permissions
- `systemd` service management and `journalctl` logs
- Nginx deployment and reverse proxying
- UFW firewall configuration
- Ansible inventory, roles, templates, handlers, and verification
- Documentation, troubleshooting, and evidence collection

## Architecture

```mermaid
flowchart LR
    H[Host workstation] -->|Vagrant + VirtualBox| C[control\n192.168.56.10]
    H -->|localhost:8081| W1[web1\n192.168.56.11]
    H -->|localhost:8082| W2[web2\n192.168.56.12]
    C -->|SSH / Ansible| W1
    C -->|SSH / Ansible| W2
    W1 -->|Nginx :80| A1[Health API :9000]
    W2 -->|Nginx :80| A2[Health API :9000]
```

## Host requirements

- 64-bit host with hardware virtualisation enabled
- Recommended: 8 GB RAM or more, with about 4 GB free for the lab
- VirtualBox
- Vagrant 2.4+
- OpenSSH client (`ssh-keygen`)
- Internet access for the first box/package download

> The lab defaults to `bento/ubuntu-24.04`. Override it with `LAB_BOX` if required.

## Start here

### Windows PowerShell

```powershell
powershell -ExecutionPolicy Bypass -File scripts/generate-lab-key.ps1
vagrant up --provider=virtualbox
vagrant ssh control
```

### Linux/macOS/Git Bash

```bash
bash scripts/generate-lab-key.sh
vagrant up --provider=virtualbox
vagrant ssh control
```

Inside `control`:

```bash
cd /vagrant/ansible
ansible lab -m ping
ansible-playbook playbooks/site.yml
bash /vagrant/scripts/verify-lab.sh
```

Open from the host browser:

- `http://127.0.0.1:8081` → web1
- `http://127.0.0.1:8082` → web2
- `http://127.0.0.1:8081/healthz`
- `http://127.0.0.1:8082/healthz`

## Idempotence test

Run the playbook twice:

```bash
ansible-playbook playbooks/site.yml
ansible-playbook playbooks/site.yml
```

The second run should finish with `changed=0` unless a dynamic fact or package update requires a change.

## Useful commands

```bash
# Host
vagrant status
vagrant ssh web1
vagrant halt
vagrant destroy -f

# Control VM
lab-ansible lab -m ping
lab-playbook playbooks/site.yml

# Service and logs
sudo systemctl status nginx --no-pager
sudo systemctl status lab-health-api --no-pager
sudo journalctl -u lab-health-api -n 20 --no-pager

# Network and firewall
ip -br address
ip route
ss -lntp
sudo ufw status verbose
```

## Documentation

1. [Architecture and objectives](docs/01-architecture.md)
2. [Build guide](docs/02-build-guide.md)
3. [Validation and evidence](docs/03-validation.md)
4. [Troubleshooting runbook](docs/04-troubleshooting.md)
5. [LinkedIn evidence checklist](docs/05-linkedin-evidence-checklist.md)
6. [Manual Netplan exercise](docs/06-netplan-exercise.md)
7. [Security notes](docs/07-security-notes.md)
8. [GitHub workflow](docs/08-github-workflow.md)

## Validation / CI

GitHub Actions (`.github/workflows/ci.yml`) runs on every push and pull request: shell scripts parse, the `Vagrantfile` parses, all Ansible YAML parses, and `ansible-playbook --syntax-check` passes with the collections from `ansible/requirements.yml`. The full lab verification (`scripts/verify-lab.sh` and the idempotence test) still runs inside the VMs, since CI has no VirtualBox.

## Repository quality checklist

- No private keys or passwords committed
- Clear architecture diagram
- Reproducible commands
- Idempotent automation
- Validation script
- Troubleshooting runbook
- Screenshots based on real outputs, not staged results
