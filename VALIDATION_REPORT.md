# Validation Report

## Static validation completed

- `Vagrantfile`: Ruby syntax check passed.
- All `*.yml` files: YAML parsing passed.
- All Bash scripts: `bash -n` syntax checks passed.
- Repository review: `.lab-keys/` is excluded through `.gitignore`.
- The archive contains no generated SSH private key.

## Runtime validation required on the user's workstation

This build environment does not provide VirtualBox, Vagrant, Ansible, or an SSH key-generation binary. Therefore, the following evidence must be produced on the actual workstation:

1. `vagrant up --provider=virtualbox`
2. `ansible lab -m ping`
3. `ansible-playbook playbooks/site.yml`
4. `bash /vagrant/scripts/verify-lab.sh`
5. A second playbook run for idempotence
6. Browser and failure/recovery tests

Do not publish the LinkedIn metrics until those tests pass and the real outputs have been recorded in `PROJECT_LOG.md`.
