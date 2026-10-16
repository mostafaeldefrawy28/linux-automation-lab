# Linux Infrastructure Automation with Ansible

A reproducible Ubuntu 24.04 lab that demonstrates Linux baseline management,
secure administrative access, NGINX configuration, UFW policy, idempotence, and
configuration-drift recovery. The project is independent of application and
cloud repositories.

## Architecture

```mermaid
flowchart LR
    WSL["WSL2 Ansible controller"] -->|"SSH keys / 192.168.56.0/24"| VM
    VB["Windows Vagrant + VirtualBox"] -->|"creates and runs"| VM
    VM["Ubuntu 24.04 VM<br/>server / linux-lab<br/>192.168.56.20"]
    VM --> C["common<br/>packages, hostname, time, Chrony"]
    VM --> A["access<br/>users, sudo, hardened SSH"]
    VM --> N["nginx<br/>validated vhost and static page"]
    VM --> F["firewall<br/>UFW: SSH + HTTP from lab network"]
```

The VM uses 1 vCPU and 1 GiB RAM. VirtualBox provides a host-only management
network; UFW denies other inbound traffic and permits TCP/22 and TCP/80 only
from `192.168.56.0/24`.

## What is automated

- Ubuntu 24.04 identity, hostname `linux-lab`, timezone `Etc/UTC`, baseline
  packages, and Chrony.
- Dedicated `labadmin` and unprivileged `labuser` accounts.
- Key-only SSH, root-login denial, restricted forwarding, and preserved
  Vagrant key access.
- A validated, least-privilege sudoers file for four operational commands.
- NGINX installation, managed virtual host, static page, config test, service
  assertions, and HTTP content checks.
- UFW defaults and two allow rules, guarded by checks of the active SSH peer,
  target identity, explicit rules, and console recovery.
- Full-play idempotence plus a controlled NGINX drift-and-recovery test.

All configurable values are in
`inventories/lab/group_vars/all.yml`. Roles contain the implementation;
`playbooks/site.yml` contains orchestration only.

## Repository layout

```text
.
├── ansible.cfg
├── inventories/lab/
│   ├── hosts.yml
│   └── group_vars/all.yml
├── playbooks/site.yml
├── roles/
│   ├── common/
│   ├── access/
│   ├── nginx/
│   └── firewall/
├── scripts/
│   ├── generate-lab-admin-key.sh
│   ├── preflight.sh
│   ├── runtime-validate.sh
│   └── validate.sh
├── docs/
└── Vagrantfile
```

## Tested toolchain

- Python 3.14.4 in the project-local virtual environment
- ansible-core 2.21.5
- ansible-lint 26.10.1
- yamllint 1.38.0
- Windows Vagrant 2.4.9
- Windows VirtualBox 7.2.14
- `bento/ubuntu-24.04` version `202510.26.0`

Install only the controller packages pinned in
`requirements-controller.txt`:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements-controller.txt
```

## Run the lab from WSL2

Windows Vagrant must drive the Windows VirtualBox provider. Confirm that the
VirtualBox console opens and shows the VM login prompt before firewall changes.

```bash
cd /home/mr_robot/projects/linux-infrastructure-automation-ansible
export VAGRANT_BIN="/mnt/c/Program Files/Vagrant/bin/vagrant.exe"
export VBOXMANAGE_BIN="/mnt/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"
export PATH="$PWD/.venv/bin:$PATH"

./scripts/preflight.sh
"$VAGRANT_BIN" up --provider=virtualbox
chmod 0600 .vagrant/machines/server/virtualbox/private_key
./scripts/generate-lab-admin-key.sh
ansible linux_servers -m ansible.builtin.ping
ansible-playbook playbooks/site.yml
ansible-playbook playbooks/site.yml
./scripts/runtime-validate.sh
```

The second unchanged playbook run must report `changed=0`. SSH host keys are
stored in the ignored `.vagrant/known_hosts` file. Private keys and runtime
evidence remain under ignored `.vagrant/`; no credential belongs in Git.

## Validation

```bash
./scripts/validate.sh
find . \( -path './.venv' -o -path './.vagrant' -o -path './.git' \) \
  -prune -o \( -name '*.yml' -o -name '*.yaml' \) -type f -print0 |
  xargs -0 ./.venv/bin/yamllint
./.venv/bin/ansible-playbook --syntax-check playbooks/site.yml
./.venv/bin/ansible-lint
./scripts/runtime-validate.sh
git diff --check
```

Measured results and the controlled failures found during implementation are in:

- [Portfolio case study](docs/portfolio-case-study.md)
- [Evidence matrix](docs/evidence-matrix.md)
- [Runtime validation report](docs/runtime-validation-report.md)
- [Task 2 baseline evidence](docs/task2-validation.md)

## Scope and limitations

This is a single-node local lab. It does not claim production high availability,
centralized secrets management, CI execution, multi-distribution support, or
cloud deployment. The Windows `vagrant.exe ssh` wrapper does not handle the
WSL key path reliably on this workstation; direct WSL OpenSSH and Ansible are
the tested management paths. The VirtualBox console remains the recovery path.
