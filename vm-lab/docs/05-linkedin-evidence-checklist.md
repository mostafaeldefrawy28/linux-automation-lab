# 05 — LinkedIn Evidence Checklist

Publish evidence only after the lab passes verification.

## Recommended screenshots

1. Architecture diagram rendered from the README Mermaid block.
2. `vagrant status` showing three running VMs.
3. `ip -br address` showing the static private addresses.
4. `ansible lab -m ping` with all nodes successful.
5. First playbook recap showing configured changes.
6. Second playbook recap demonstrating idempotence.
7. Browser tabs for web1 and web2 with different node names.
8. `/healthz` JSON output.
9. `systemctl status lab-health-api` and a short `journalctl` view.
10. `ufw status verbose` showing the firewall policy.

## Do not expose

- Private SSH keys
- Home directory paths containing sensitive names
- Public IPs not required for the story
- Tokens, credentials, e-mail addresses, or client data
- Full terminal history

## Metrics to record truthfully

- Number of VMs provisioned
- Number of nodes managed by Ansible
- Time needed for manual setup versus automated rebuild, if measured
- Number of Ansible tasks changed on first and second runs
- Recovery steps tested

## Post structure

1. Problem: build a repeatable on-prem-style Linux environment.
2. Architecture: control node plus two managed web nodes.
3. Implementation: Vagrant, SSH, Linux permissions, systemd, Nginx, UFW, Ansible.
4. Validation: connectivity, service health, logs, firewall, HTTP checks, idempotence.
5. Failure test: stop/restart the service and inspect logs.
6. Lessons learned: one networking lesson, one automation lesson, one troubleshooting lesson.
7. Repository link and concise technology tags.

Use measured outputs from your own run. Do not claim production usage or performance improvements that were not tested.
