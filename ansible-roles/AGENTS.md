# AGENTS.md

This file covers one project that exists twice, with identical content: `gitlab.com/defo14/linux-infrastructure-automation-ansible` (public) and `github.com/mostafaeldefrawy28/linux-infrastructure-automation-ansible` (private). Verified identical on `README.md`, `playbooks/site.yml`, `roles/nginx/tasks/main.yml` and the root file list. Keep both copies in step, or drop one deliberately.

## What this repository is

A reproducible single-node Ubuntu 24.04 lab driven by Windows Vagrant + VirtualBox from WSL2: baseline packages and Chrony, `labadmin` and `labuser` accounts, key-only SSH with root login denied, a validated least-privilege sudoers file, NGINX with a managed vhost and static page, and UFW allowing only TCP/22 and TCP/80 from `192.168.56.0/24`. Roles: `common`, `access`, `nginx`, `firewall`. Orchestration is only `playbooks/site.yml`; every value lives in `inventories/lab/group_vars/all.yml`. Validation is a documented chain: `scripts/validate.sh`, yamllint, syntax check, ansible-lint, `scripts/runtime-validate.sh`, `git diff --check`. There is no CI.

The lab's own claim: full-play idempotence (`changed=0` on the second run) plus a controlled NGINX drift-and-recovery test.

## Hard rules

- No credential, private key or kubeconfig in Git. `.vagrant/` holds the machine private key, the known_hosts file and runtime evidence, and stays ignored.
- The second, unchanged `ansible-playbook playbooks/site.yml` run must report `changed=0`. A change that breaks idempotence is a blocker, not a style issue.
- Do not weaken the security baseline to make a task easier: no password authentication, no root login, no UFW widening beyond the lab network, no sudoers entry beyond the documented four commands.
- `ansible.cfg` keeps `host_key_checking = True` and the `UserKnownHostsFile` under `.vagrant/`. Removing host key checking is a finding.
- Vagrant on Windows must drive the Windows VirtualBox provider; the documented `VAGRANT_BIN` and `VBOXMANAGE_BIN` exports are part of the setup, not noise.
- Pin the controller toolchain: `requirements-controller.txt` (ansible-core 2.21.5, ansible-lint 26.10.1, yamllint 1.38.0). Do not install into a global Python.

## Commands

- Controller setup: `python3 -m venv .venv` then `.venv/bin/python -m pip install -r requirements-controller.txt`
- Preflight: `./scripts/preflight.sh`
- Lab up: `"$VAGRANT_BIN" up --provider=virtualbox`, then `chmod 0600 .vagrant/machines/server/virtualbox/private_key`, then `./scripts/generate-lab-admin-key.sh`
- Reachability: `ansible linux_servers -m ansible.builtin.ping`
- Apply: `ansible-playbook playbooks/site.yml` (run it twice; the second run must be `changed=0`)
- Runtime check: `./scripts/runtime-validate.sh`
- Static chain: `./scripts/validate.sh`, the documented yamllint `find`/`xargs` command, `./.venv/bin/ansible-playbook --syntax-check playbooks/site.yml`, `./.venv/bin/ansible-lint`, `git diff --check`

## Code Review Rules

- A role change must keep the second playbook run at `changed=0`. Say whether you ran it twice.
- `inventories/lab/group_vars/all.yml` stays the only place values live; a literal IP, username or path inside a task is a finding.
- `playbooks/site.yml` stays orchestration only: no tasks inline.
- Firewall and access changes must keep the SSH-safety guards and the console-recovery path described in the README.
- README, `docs/` and the evidence files must only claim runs that happened, with the command used.
- If both hosted copies exist, a change lands in both or the difference is stated.

## Before opening a pull request

Run `$pre-merge-ansible-lab-review`.
