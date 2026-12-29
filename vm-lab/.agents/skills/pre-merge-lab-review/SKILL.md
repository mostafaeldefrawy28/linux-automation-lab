---
name: pre-merge-lab-review
description: Pre-merge review for the Linux VM and Ansible lab changes to the Vagrantfile, inventory, roles, playbooks or scripts. Use before opening a pull request, and when asked whether a lab change is safe or still reproducible. Skip changes limited to documentation wording with no command, inventory or role impact.
---

# Pre-merge review (Linux VM + Ansible lab)

Read-only. Report findings; do not edit files unless asked. The combined repository's root `.github/workflows/ci.yml` checks YAML, playbook syntax, shell scripts and Vagrantfiles for both labs. Verify playbook execution and idempotence in the VMs for changes that require runtime evidence.

## Inputs

`git diff --stat main...HEAD` plus the diff. Review-worthy paths: `Vagrantfile`, `ansible/`, `scripts/`, `docs/`, `evidence/`.

## Step 1: secrets and state

- No SSH private key, `.pem`, `id_ed25519`, `.lab-keys/` content or `.vagrant/` content in the diff.
- `git status --short` shows no untracked key material that a careless `git add -A` would pick up.
- No password, token or host credential added to a role, a group_vars file or a script.

## Step 2: inventory and Vagrant agreement

- `ansible/inventory/hosts.ini` still lists `control` 192.168.56.10, `web1` 192.168.56.11, `web2` 192.168.56.12, user `devops`, and the `lab` group still includes both children.
- `Vagrantfile` IPs and host ports still match that inventory and the README's URLs.
- Any new host is added in both places, plus `docs/01-architecture.md`.

## Step 3: roles and idempotence

- `ansible-playbook playbooks/site.yml` applies cleanly, and a second run reports no unexpected `changed` tasks. If you could not run it, say so.
- Handlers still fire on change rather than on every run.
- No task disables host key checking, opens UFW wider than the documented ports, or creates a password-login user.
- Templates and `group_vars/all.yml` still hold every value the roles reference; no literal IP or username buried in a task.

## Step 4: scripts

- `scripts/verify-lab.sh` still checks connectivity, hostnames and addresses, service state, firewall state, HTTP and recent logs.
- `scripts/collect-evidence.sh` still refuses to run outside the control VM.
- `scripts/bootstrap-*.sh` and the key generators keep `set -euo pipefail`.
- Anything that needs sudo says so, and does not assume an interactive password.

## Step 5: documentation and evidence

- `docs/01-08` match the commands and addresses that exist now.
- `VALIDATION_REPORT.md` and `PROJECT_LOG.md` only claim runs that happened, with command and date.
- `evidence/` keeps `.gitkeep`, and any added capture is free of keys, tokens and host credentials.

## Output

| Severity | Finding | File:line | Why it matters | Suggested fix |

Then one line: `safe to open the PR: yes` or `no`.

Verdict rules: any Critical or High finding means `no`. A playbook or verify run that was not done means `no` unless the change is documentation-only. Otherwise `yes`, with what ran and what did not.
