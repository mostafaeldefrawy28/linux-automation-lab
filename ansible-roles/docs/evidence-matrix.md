# Evidence matrix

| Requirement | Implementation evidence | Runtime evidence |
|---|---|---|
| Ubuntu 24.04 baseline | `roles/common/tasks/main.yml` | OS assertion passed; hostname `linux-lab`, timezone `Etc/UTC` |
| Baseline packages | Inventory package list and APT module | ca-certificates, curl, vim-tiny, and Chrony present |
| Time synchronization | Chrony systemd management | `chrony` active/enabled; `NTPSynchronized=yes` |
| Dedicated users | `roles/access/tasks/main.yml` | `labadmin` and `labuser` resolve through `getent` |
| Admin key authentication | Managed `authorized_keys` | Fresh `labadmin` SSH returned `labadmin` |
| Vagrant access preserved | Post-change Vagrant key test | Fresh Vagrant SSH returned `vagrant` |
| Least-privilege sudo | Validated `90-lab-admin` template | NGINX status allowed; `id` denied; labuser sudo denied |
| SSH hardening | `00-ansible-hardening.conf` | Root/password/keyboard login and forwarding disabled |
| NGINX virtual host | Jinja2 vhost and page templates | `nginx -t` passed; service active/enabled |
| HTTP response | URI assertion in nginx and firewall roles | HTTP 200 with managed content marker |
| Firewall safety gate | Peer, target, console flag, and pre-rule assertions | Peer source `192.168.56.1`; SSH survived activation |
| Restricted firewall | UFW defaults and explicit rules | Active; exactly TCP/22 and TCP/80 from `192.168.56.0/24` |
| Idempotence | Full `site.yml` executed unchanged | `ok=66 changed=0 failed=0 unreachable=0` twice |
| Drift recovery | NGINX page remains template-managed | Recovery `ok=66 changed=1`; next run `changed=0` |
| Static quality | Validation scripts and pinned tools | syntax-check, ansible-lint, yamllint, shell syntax passed |
| Recovery path | VirtualBox graphical console | Captured `tty1` login prompt while VM was running |

Runtime logs and screenshots are intentionally stored under ignored
`.vagrant/evidence/`; they can contain machine-specific details and do not
belong in source control.
