---
name: pre-merge-ansible-lab-review
description: Pre-merge review for the Ansible Linux lab changes to roles, the playbook, inventory, group_vars, ansible.cfg, Vagrantfile or the validation scripts. Use before opening a pull request, and when asked whether a lab change is safe, idempotent or reproducible. Skip documentation-only wording changes that touch no command, role or inventory value.
---

# Pre-merge review (Ansible Linux lab)

Read-only. Report findings; do not edit files unless asked. No CI exists, so this review plus an actual two-run playbook execution is the gate. This project exists in two places (GitLab public, GitHub private) with identical content; check both if you are preparing a change for both.

## Inputs

`git diff --stat main...HEAD` plus the diff. Review-worthy paths: `playbooks/`, `roles/`, `inventories/`, `ansible.cfg`, `Vagrantfile`, `scripts/`, `requirements-controller.txt`.

## Step 1: static chain

Run and keep the output:

- `./scripts/validate.sh`
- the documented yamllint command over every `*.yml`/`*.yaml` outside `.venv`, `.vagrant` and `.git`
- `./.venv/bin/ansible-playbook --syntax-check playbooks/site.yml`
- `./.venv/bin/ansible-lint`
- `git diff --check`

If the venv or a tool is missing, say the check did not run.

## Step 2: idempotence, which is the point of this lab

- `ansible-playbook playbooks/site.yml` twice: the second run must report `changed=0`, `failed=0`, `unreachable=0`.
- If you cannot run the playbook, say so explicitly and mark the review incomplete. Do not infer idempotence from reading a task.

## Step 3: security baseline

- `ansible.cfg` still has `host_key_checking = True` and the known_hosts path under `.vagrant/`.
- SSH stays key-only with root login denied; no task enables `PasswordAuthentication`.
- The sudoers file still grants only the documented four commands, and is still validated before install.
- UFW still defaults to deny and allows only 22 and 80 from the lab network, with the SSH-safety guard intact.
- No credential, private key or `.vagrant/` artifact in the diff.

## Step 4: structure

- `inventories/lab/group_vars/all.yml` is still the single source of values; no literal IP, hostname, username or path in a task.
- `playbooks/site.yml` still contains only plays and role references.
- Role tasks, handlers and templates agree: a template variable without a default in `group_vars` is a finding.
- `scripts/validate.sh` and `scripts/runtime-validate.sh` still cover what the README says they cover.

## Step 5: claims and the second copy

- README and `docs/` only claim runs that happened, with command and date.
- If the change is meant for both hosted copies, both get it, or the difference is stated in the report.

## Output

| Severity | Finding | File:line | Why it matters | Suggested fix |

Then one line: `safe to open the PR: yes` or `no`.

Verdict rules: any Critical or High finding means `no`. Idempotence not demonstrated means `no`. A static check that could not run means `no`, naming the missing tool. Otherwise `yes`, with what ran and what did not.
