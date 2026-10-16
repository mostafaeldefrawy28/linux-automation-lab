# Task 2 validation evidence

Validation date: 2026-10-16
Controller: WSL2, Python 3.14.4
Target: Ubuntu 24.04 Noble, `server` at `192.168.56.20`

## Pinned tooling

- Vagrant 2.4.9
- VirtualBox 7.2.14
- `bento/ubuntu-24.04` 202510.26.0 for VirtualBox
- ansible-core 2.21.5
- ansible-lint 26.10.1
- yamllint 1.38.0

No external Ansible collection is required.

## Static validation

```text
YAML validation: exit=0
Shell syntax validation: exit=0
Ansible syntax validation: exit=0
yamllint: exit=0
ansible-lint: exit=0, 0 failures and 0 warnings
Vagrant validate: exit=0
Ansible inventory graph: exit=0, one host named server
```

## Identity and connectivity gate

WSL reached the VM host-only address with zero packet loss. Direct SSH and the
Ansible ping module both returned exit 0. The verified target state was:

```text
user=vagrant
hostname=linux-lab
distribution=Ubuntu
version=24.04
codename=noble
private address=192.168.56.20/24
```

Windows Vagrant initially created the generated private key with mode 0644. WSL
OpenSSH correctly rejected it. Changing only that generated file to mode 0600
resolved the connection; no firewall or network setting was changed.

## First baseline run

Command:

```bash
.venv/bin/ansible-playbook playbooks/site.yml
```

Result, exit 0:

```text
server : ok=13 changed=1 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0
```

The package installation task was the only changed task.

APT installed `chrony` 4.5-1ubuntu4.2 and its automatic dependency
`tzdata-legacy` 2026e-0ubuntu0.24.04.1. It upgraded `tzdata` to the matching
2026e release and removed `systemd-timesyncd`, which conflicts with Chrony. The
other requested baseline packages were already present in the box.

## Second unchanged run

The same command was run again without changing source, variables, inventory, or
target state. Result, exit 0:

```text
server : ok=13 changed=0 unreachable=0 failed=0 skipped=0 rescued=0 ignored=0
```

After replacing deprecated top-level fact references, a final run also returned
`ok=13 changed=0 unreachable=0 failed=0` with no deprecation warnings.

## Runtime assertions

```text
hostname=linux-lab
timezone=Etc/UTC
NTP synchronized=yes
Chrony active=active
Chrony enabled=enabled
ca-certificates=20240203
chrony=4.5-1ubuntu4.2
curl=8.5.0-2ubuntu10.6
vim-tiny=2:9.1.0016-1ubuntu7.9
```

All assertion and package-version queries returned exit 0. One VirtualBox VM was
running at the end of validation. The VM and its disk were left intact.
