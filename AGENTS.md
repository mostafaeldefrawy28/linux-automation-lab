# AGENTS.md

This repository combines two independent Ubuntu 24.04 Vagrant/Ansible labs. Read `ansible-roles/AGENTS.md` and `vm-lab/AGENTS.md` for their inventory, toolchain, evidence and review requirements. The combined repository is the integration point; upstream history is retained.

## Shared rules

- Keep SSH key-only, root login denied where configured, and host key checking enabled. Keep the existing SSH-safety guards, narrowly scoped UFW rules and least-privilege sudoers policy.
- Never commit credentials, private keys, `.vagrant/`, `.lab-keys/`, VM disks, or generated machine-specific secrets. Preserve existing evidence and `.gitkeep` files.
- Preserve each lab's inventory/Vagrantfile mapping, role boundaries, variable locations, and VM-only script guards. Do not destroy VMs or delete runtime evidence.
- An unchanged second playbook run must report `changed=0`. Report actual runs and any runtime checks still pending. Date recorded evidence and include the command used.
- Keep the single-server controller toolchain pinned in `ansible-roles/requirements-controller.txt` and install in a virtual environment. Windows Vagrant must use Windows VirtualBox for the WSL single-server workflow.
- Run the relevant imported review skill before opening a pull request. For shared changes, validate both labs using CI commands. Do not merge pull requests automatically.

## Validation

GitHub Actions runs the root `.github/workflows/ci.yml` on pull requests, pushes to `main` and manual dispatch. The labs' nested workflows are retained for history. The combined repository has no GitLab CI definition. The root workflow runs static checks; VM provisioning, idempotence and runtime evidence require the labs.

- YAML: `yamllint -d relaxed` on both labs' playbook, inventory and role YAML files.
- Syntax: from `ansible-roles/`, run `ansible-playbook -i inventories/lab/hosts.yml playbooks/site.yml --syntax-check`.
- For the three-VM check, follow the root workflow to download `community.general` 10.7.9 from the pinned GitHub commit, verify SHA-256 and install the extracted collection with `ansible-galaxy collection install --offline`. From `vm-lab/ansible/`, run `ansible-playbook -i inventory/hosts.ini playbooks/site.yml --syntax-check`. The control VM uses `requirements.yml` during bootstrap.
- Shell: `shellcheck -S warning ansible-roles/scripts/*.sh vm-lab/scripts/*.sh`.
- Ruby: `ruby -c ansible-roles/Vagrantfile` and `ruby -c vm-lab/Vagrantfile`.
