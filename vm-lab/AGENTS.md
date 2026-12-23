# AGENTS.md

## What this repository is

Linux VM & Ansible Administration Lab: three Ubuntu 24.04 virtual machines built by Vagrant + VirtualBox, administered from `control` (192.168.56.10) against `web1` (192.168.56.11, host port 8081) and `web2` (192.168.56.12, host port 8082). Ansible lives under `ansible/`: `inventory/hosts.ini` with a `lab` group, `playbooks/site.yml` applying `common` to every node and `nginx` to the web nodes, and roles in `ansible/roles/`. `scripts/` bootstraps the control node and the nodes, collects evidence, generates lab keys, and verifies the lab. `docs/01-08` are the written lab guide. `evidence/` is where collected output goes. CI is GitHub Actions (`.github/workflows/ci.yml`): shell/Vagrantfile/YAML syntax plus `ansible-playbook --syntax-check`. It cannot boot the VMs, so idempotence and `verify-lab.sh` remain local, in-VM checks.

This is a learning-and-evidence project: the point is a reproducible lab and recorded proof, not a deployed service.

## Hard rules

- Never commit SSH keys or private material. `.lab-keys/` is gitignored and `scripts/generate-lab-key.sh` writes there. A key, a `.pem`, or an `id_ed25519` in a diff is Critical.
- Do not commit Vagrant state or VM disks: `.vagrant/` is gitignored and must stay that way.
- The inventory must match the Vagrantfile: `control` 192.168.56.10, `web1` 192.168.56.11, `web2` 192.168.56.12, user `devops`. Changing one without the other breaks the lab silently.
- Do not run `vagrant destroy` or delete `evidence/` contents. The evidence is the deliverable.
- Scripts that must run inside the control VM check for `/vagrant/ansible` and exit otherwise. Run them from the VM, not from the host, and do not remove that guard.
- `PROJECT_LOG.md` and `VALIDATION_REPORT.md` are the record of what was actually run. Do not add a result that was not produced.

## Commands

- Bring up the lab: `vagrant up` (from the repo root)
- Connect: `vagrant ssh control`
- Inside the control VM: `./scripts/bootstrap-control.sh`, then `ansible lab -m ping`
- Apply: `cd ansible && ansible-playbook playbooks/site.yml`
- Verify: `./scripts/verify-lab.sh` (connectivity, hostnames and addresses, service state, firewall state, HTTP checks, recent application logs)
- Evidence: `./scripts/collect-evidence.sh` writes into `evidence/`
- Keys: `./scripts/generate-lab-key.sh` on Linux/macOS, `./scripts/generate-lab-key.ps1` on Windows

## Code Review Rules

- A role change must keep the playbook idempotent: a second `ansible-playbook` run reports no unexpected `changed` tasks. Say whether you ran it twice.
- Inventory and Vagrantfile addresses stay in sync, and the `lab` group keeps both `control_nodes` and `web`.
- No task may disable SSH host key checking, weaken UFW, or add a password-authenticated user. Those are the lab's teaching points, not obstacles.
- Documentation changes under `docs/` must match the commands actually in `scripts/` and `ansible/`.
- `evidence/` keeps `.gitkeep`; adding captured output is fine, adding machine-specific secrets is not.
- Claims in `VALIDATION_REPORT.md` name the command and the date, or they are removed.

## Before opening a pull request

Run `$pre-merge-lab-review`.
