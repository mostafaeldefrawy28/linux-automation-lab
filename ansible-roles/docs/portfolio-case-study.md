# Portfolio case study

## Problem

The goal was to build an independent Linux infrastructure project that proves
day-to-day administration and safe configuration management without duplicating
an EKS platform or an application deployment repository. The lab had to be
small enough to reproduce locally while still producing runtime evidence.

## Solution

One Ubuntu 24.04 VM is created by Windows Vagrant and VirtualBox. Ansible runs
from WSL2 through the VirtualBox host-only network. Four roles apply a Linux
baseline, secure access, NGINX, and UFW.

```mermaid
flowchart TB
    Operator["Engineer in WSL2"]
    Controller["Ansible Core 2.21.5<br/>explicit inventory"]
    Provider["Vagrant 2.4.9 + VirtualBox 7.2.14"]
    Server["Ubuntu 24.04<br/>linux-lab / 192.168.56.20"]
    Web["NGINX :80"]
    SSH["OpenSSH :22"]
    FW["UFW default deny"]

    Operator --> Controller
    Operator --> Provider
    Provider --> Server
    Controller -->|"key-based SSH"| FW
    FW --> SSH
    FW --> Web
    SSH --> Server
    Web --> Server
```

The roles use native Ansible modules for packages, users, files, templates,
services, and HTTP checks. Commands are limited to validation tools and UFW,
whose Ansible module would require an additional collection.

## Security and recovery design

- The generated admin key stays in ignored `.vagrant/keys/`.
- `labadmin` receives only four passwordless operational commands.
- `labuser` has no sudo access.
- The Vagrant account and its existing key remain valid.
- The admin key is tested before password authentication is disabled.
- `sshd -t`, `nginx -t`, and `visudo -cf` validate managed configuration.
- UFW checks the live SSH peer `192.168.56.1`, target IP, recovery flag, and
  both allow rules before activation.
- A captured VirtualBox display showed the Ubuntu `tty1` login prompt before
  firewall activation. No host firewall or network setting was changed.

## Measured outcome

The complete playbook converged at `ok=66 changed=0 failed=0 unreachable=0`
on repeated unchanged runs. A deliberate replacement of the managed NGINX page
was visible over HTTP. The next playbook run restored it with exactly one
change, and the following run returned to `changed=0`.

NGINX 1.24.0 and `nginx-common` were installed during this task. UFW 0.36.2
was already present in the Bento image, so Ansible verified it and activated
the managed policy without an unnecessary package change.

## Engineering findings

Two safety checks failed during implementation and prevented false success:

1. `SSH_CONNECTION` was absent from facts collected through sudo. UFW had not
   been activated at that point. The role now reads active SSH peers with
   `ss` and validates the translated VirtualBox source address.
2. Ubuntu reported routed traffic as `disabled`, while the initial assertion
   expected different wording. SSH for both users and HTTP already worked after
   activation. The final assertion checks the enforced incoming/outgoing
   defaults and exact allow-rule set.

These failures were corrected in code and followed by clean full runs.

## ATS-ready CV bullets

- Built an idempotent Ansible automation lab for Ubuntu 24.04 covering package
  management, hostname/time configuration, Chrony, systemd assertions, and
  repeatable VirtualBox/Vagrant provisioning; achieved `changed=0` on
  unchanged full runs.
- Hardened Linux access with dedicated admin and standard users, SSH public-key
  authentication, validated OpenSSH drop-ins, and command-scoped sudo; verified
  both approved SSH paths and denied unauthorized privilege escalation.
- Automated NGINX and UFW with Jinja2 templates, pre-reload configuration tests,
  lab-network-only SSH/HTTP rules, HTTP 200 checks, and a controlled drift test
  that restored the managed page with exactly one Ansible change.
