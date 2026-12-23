# Validation Report

## Static validation — 2026-12-22

| Check | Command | Result |
|---|---|---|
| Shell syntax | `for script in scripts/*.sh; do bash -n "$script" \|\| exit $?; done` | Passed for all five Bash scripts |
| Vagrantfile syntax | `/opt/vagrant/embedded/bin/ruby -c Vagrantfile` | Passed (`Syntax OK`) using Vagrant's bundled Ruby |
| Ansible YAML | Python `yaml.safe_load` for each file matching `ansible/**/*.yml` | Passed for all seven YAML files |
| Ansible collections | `ansible-galaxy collection install -r ansible/requirements.yml` | Passed; `community.general` 10.7.9 installed |
| Playbook syntax | From `ansible/`, `ansible-playbook -i inventory/hosts.ini playbooks/site.yml --syntax-check` | Passed with Ansible Core 2.20.1 |
| Git ignore policy | `git check-ignore .lab-keys/ansible .vagrant/machines/control/virtualbox/id` | Both paths ignored |
| Tracked lab state and key files | `git ls-files 'evidence/**' '.lab-keys/**' '*.pem' '*id_ed25519*'` (before documentation edits) | Only `evidence/.gitkeep` listed |

The checks above validate repository syntax and configuration. Vagrant 2.4.9 was available, but `command -v VBoxManage` returned no executable on this workstation. VirtualBox and the lab VMs were unavailable for runtime checks.

## Runtime validation status

| Check | Command or procedure | Result |
|---|---|---|
| VM startup | `vagrant up --provider=virtualbox`, then `vagrant status` | Not yet run |
| Static IP addressing | `vagrant ssh control -c "hostname; ip -br address"` (repeat for both web nodes) | Not yet run |
| Ansible connectivity | Inside control, `ansible lab -m ping` | Not yet run |
| Configuration | Inside control, `cd /vagrant/ansible` and `ansible-playbook playbooks/site.yml` | Not yet run |
| Service, firewall, HTTP and log checks | `bash /vagrant/scripts/verify-lab.sh` | Not yet run |
| Idempotence | Repeat `ansible-playbook playbooks/site.yml` and compare the recap | Not yet run |
| Host browser | Open `http://127.0.0.1:8081`, `http://127.0.0.1:8082` and their `/healthz` endpoints | Not yet run |
| Failure and recovery | Follow the stop/start and HTTP checks in [the validation guide](docs/03-validation.md#failure-test) | Not yet run |
| Evidence collection | `bash /vagrant/scripts/collect-evidence.sh` | Not yet run |

Follow the [build guide](docs/02-build-guide.md) for the complete workflow and record observed outputs and dates in [PROJECT_LOG.md](PROJECT_LOG.md). Update this report and the LinkedIn draft after producing runtime evidence. The evidence directory contains collection instructions and `.gitkeep` until genuine captures are added.
