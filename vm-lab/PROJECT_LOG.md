# Project Execution Log

## Environment and lab configuration

- Planned guests: `control` (192.168.56.10), `web1` (192.168.56.11) and `web2` (192.168.56.12).
- Guest image: `bento/ubuntu-24.04` by default, configurable with `LAB_BOX`; downloaded box version has not yet been recorded.
- Virtualisation: VirtualBox, with Vagrant 2.4 or newer.
- Planned guest allocation: 3,584 MB RAM and three vCPUs total.
- Workstation OS, CPU architecture, RAM, Vagrant version and VirtualBox version for a completed lab run: not yet recorded.
- Lab execution date: not yet recorded.

## Build results

| Check | Command | Recorded result |
|---|---|---|
| VM creation | `vagrant up --provider=virtualbox` | Not yet run |
| Static networking | `vagrant ssh control -c "hostname; ip -br address"` (repeat for `web1` and `web2`) | Not yet run |
| Ansible connectivity | `ansible lab -m ping` | Not yet run |
| Initial configuration | `ansible-playbook playbooks/site.yml` | Not yet run |
| Idempotence | Repeat `ansible-playbook playbooks/site.yml` | Not yet run |
| Lab verification | `bash /vagrant/scripts/verify-lab.sh` | Not yet run |

Run the Ansible and verification commands inside the control VM, following the [build guide](docs/02-build-guide.md). Static checks performed during documentation completion are recorded separately in the [validation report](VALIDATION_REPORT.md).

## Problems encountered

No runtime troubleshooting results have been recorded. The [troubleshooting runbook](docs/04-troubleshooting.md) describes how to investigate VM startup, networking, SSH, Nginx, service health and idempotence failures.

## Failure and recovery test

The documented test stops `lab-health-api` on `web1`, requests `/healthz` through Nginx, restarts the service, checks the endpoint again and inspects the journal and Nginx error log. An upstream error while the API is stopped and a successful response after restart are expected outcomes.

This exercise has not yet been run. Its observed responses, log evidence and recovery time have not been recorded. See the commands in the [validation runbook](docs/03-validation.md#failure-test).

## Learning objectives

1. Verify private IP addressing, hostname resolution and SSH connectivity between the three VMs.
2. Inspect systemd service state and journal logs for the Python health API.
3. Apply Ansible roles and compare first- and second-run recaps to assess idempotence.
4. Diagnose and recover a stopped service using HTTP responses and logs.

## Portfolio facts

- The Vagrantfile defines three VMs; the number actually provisioned has not yet been recorded.
- The inventory defines three Ansible-managed nodes. The number successfully reached has not yet been recorded.
- The common role defines the health API and UFW configuration for all nodes; the Nginx role defines the web service for both web nodes.
- Firewall test results and second-run changed counts have not yet been recorded.
- Repository: https://github.com/mostafaeldefrawy28/linux-vm-ansible-lab
