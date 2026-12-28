# Linux Automation Lab

[![CI](https://github.com/mostafaeldefrawy28/linux-automation-lab/actions/workflows/ci.yml/badge.svg)](https://github.com/mostafaeldefrawy28/linux-automation-lab/actions/workflows/ci.yml)

Two complementary Ubuntu 24.04 labs for repeatable Linux administration: a hardened single server with reusable Ansible roles, and a three-VM control/web topology for practicing provisioning, automation and service verification.

| Lab | Architecture | Entry point |
|---|---|---|
| [Ansible roles](ansible-roles/README.md) | WSL controller → Vagrant/VirtualBox `server` (`192.168.56.20`), with common, access, NGINX and UFW roles | `ansible-roles/playbooks/site.yml` |
| [VM lab](vm-lab/README.md) | Vagrant/VirtualBox `control` (`192.168.56.10`) → `web1` (`.11`) and `web2` (`.12`), with NGINX and a health API | `vm-lab/ansible/playbooks/site.yml` |

Each lab maintains its own Vagrantfile, inventory, Ansible configuration, scripts and evidence. Start commands from the corresponding directory. Use a machine with Vagrant, VirtualBox and enough RAM for the selected topology.

## Run the single-server lab

From the repository root in WSL2:

```bash
cd ansible-roles
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements-controller.txt
export PATH="$PWD/.venv/bin:$PATH"
export VAGRANT_BIN="/mnt/c/Program Files/Vagrant/bin/vagrant.exe"
export VBOXMANAGE_BIN="/mnt/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"
./scripts/preflight.sh
"$VAGRANT_BIN" up --provider=virtualbox
chmod 0600 .vagrant/machines/server/virtualbox/private_key
./scripts/generate-lab-admin-key.sh
ansible linux_servers -m ansible.builtin.ping
ansible-playbook playbooks/site.yml
ansible-playbook playbooks/site.yml
./scripts/runtime-validate.sh
```

The [original runtime report](ansible-roles/docs/runtime-validation-report.md) records the October 2026 VM runs, including a second unchanged run with `changed=0` and NGINX drift recovery. Follow the [lab guide](ansible-roles/README.md) for SSH and firewall recovery details.

## Run the three-VM lab

From the repository root on a host with a working VirtualBox provider:

```bash
cd vm-lab
bash scripts/generate-lab-key.sh
vagrant up --provider=virtualbox
vagrant ssh control
```

Inside the control VM:

```bash
cd /vagrant/ansible
ansible lab -m ping
ansible-playbook playbooks/site.yml
ansible-playbook playbooks/site.yml
bash /vagrant/scripts/verify-lab.sh
```

Check `http://127.0.0.1:8081/healthz` and `http://127.0.0.1:8082/healthz` from the host. The [validation report](vm-lab/VALIDATION_REPORT.md) records static checks and the outstanding VM runtime checks. The [build guide](vm-lab/docs/02-build-guide.md) covers Windows key generation and the full workflow.

## Validation

GitHub Actions runs YAML linting, both Ansible playbook syntax checks, ShellCheck and Ruby syntax checks for both Vagrantfiles. VM provisioning, the second-run `changed=0` assertion and runtime checks require VirtualBox. The combined repository's checks are static; the original runtime evidence remains dated and linked above.

## Project history

The `ansible-roles/` and `vm-lab/` trees were imported with Git subtree, preserving their source commit histories. The original repositories were merged into this repository and deleted on 2026-12-28:

- Linux infrastructure automation (`linux-infrastructure-automation-ansible`), now in `ansible-roles/` ([GitLab copy](https://gitlab.com/defo14/linux-infrastructure-automation-ansible))
- Linux VM and Ansible lab (`linux-vm-ansible-lab`), now in `vm-lab/`
