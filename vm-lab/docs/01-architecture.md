# 01 — Architecture and Learning Objectives

## Nodes

| Node | IP | Purpose | Main services |
|---|---:|---|---|
| control | 192.168.56.10 | Ansible control node | SSH client, Ansible |
| web1 | 192.168.56.11 | Managed web server | SSH, Nginx, health API |
| web2 | 192.168.56.12 | Managed web server | SSH, Nginx, health API |

Each VM also receives a NAT interface from Vagrant for package downloads. The `192.168.56.0/24` interface is the static private management network.

## Skills demonstrated

1. **Virtualisation:** declarative multi-machine Vagrant environment.
2. **Networking:** static addressing, routing inspection, DNS/hosts resolution, port listening checks.
3. **Access:** SSH keys, non-root administration, controlled passwordless sudo for a disposable lab.
4. **Identity and permissions:** users, groups, system accounts, setgid directories, file modes.
5. **Service operations:** systemd unit deployment, restart policy, service enablement, journal logs.
6. **Web operations:** Nginx configuration, reverse proxying, health endpoint.
7. **Firewalling:** deny incoming by default, permit required SSH and HTTP traffic.
8. **Automation:** Ansible inventory, roles, variables, templates, handlers, and idempotence.
9. **Operations discipline:** validation, evidence, and troubleshooting documentation.

## Success criteria

- All three nodes respond to Ansible ping.
- The nodes have the planned static IP addresses.
- `nginx` is active on web1 and web2.
- `lab-health-api` is active on all nodes.
- UFW is active with only required inbound ports allowed.
- Both web pages and health endpoints return HTTP 200.
- A second Ansible run is idempotent.
