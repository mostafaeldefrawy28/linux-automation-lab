# Lab evidence

This directory currently contains no captured runtime output. The lab's evidence is collected from an actual VM run using the commands below.

After applying the playbook, run the collection script from the control VM:

```bash
vagrant ssh control
bash /vagrant/scripts/collect-evidence.sh
```

The script writes a UTC-timestamped subdirectory containing the following files:

- `01-date.txt` and `02-os.txt` — capture time and guest environment.
- `03-ansible-version.txt` through `06-network.txt` — Ansible version, inventory, connectivity and addressing.
- `07-users.txt` through `12-journal.txt` — users, permissions, services, Nginx, firewall policy and application logs.
- `13-http.txt` — landing page and health API checks for the two web nodes.
- `SHA256SUMS` — checksums for the captured text files.

The collector does not apply the playbook or repeat the idempotence and failure/recovery tests. Record those results separately in [PROJECT_LOG.md](../PROJECT_LOG.md) and update [VALIDATION_REPORT.md](../VALIDATION_REPORT.md).

Follow the [validation guide](../docs/03-validation.md) and [evidence checklist](../docs/05-linkedin-evidence-checklist.md) for additional output and screenshots. Review captures for private keys, credentials and sensitive machine details before committing them.
