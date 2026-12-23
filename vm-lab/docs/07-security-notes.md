# 07 — Security Notes

This is a disposable local lab, not a production baseline.

## Deliberate lab choices

- `devops` receives passwordless sudo so Ansible can demonstrate privilege escalation without storing passwords.
- SSH host-key checking is enabled in `ansible/ansible.cfg`. Ansible uses `StrictHostKeyChecking=accept-new` to accept first-seen host keys and reject changed keys.
- Host HTTP forwarding binds only to `127.0.0.1`.
- The private Ansible key is copied into the control VM and excluded from Git.

## Production changes

- Use a secrets manager or SSH certificate authority.
- Keep host-key verification enabled and manage `known_hosts`.
- Limit sudo commands instead of unrestricted NOPASSWD access.
- Restrict firewall source CIDRs to trusted management networks.
- Apply security updates through a controlled maintenance process.
- Centralise logs and alerts.
- Use immutable images or automated hardening baselines.
- Separate management, application, and storage networks.
