# LinkedIn Post Template — complete after validation

I built a reproducible Linux administration lab to strengthen my hands-on deployment and operations skills.

The environment includes three Ubuntu VMs: one Ansible control node and two managed Nginx nodes connected through a static private network.

What I implemented:
- Multi-machine provisioning with Vagrant and VirtualBox
- Static private IP addressing and hostname resolution
- SSH key-based access and Linux user/group permissions
- A custom Python health API managed by systemd
- Nginx configuration and reverse proxying
- UFW firewall policies
- Ansible roles, templates, handlers, and automated validation

Validation performed:
- [INSERT: number] nodes reached successfully through Ansible
- HTTP and `/healthz` checks passed on both web nodes
- Service state and logs verified using `systemctl` and `journalctl`
- Firewall rules validated
- A second Ansible run completed with [INSERT: changed count], demonstrating idempotence
- Failure/recovery test: [INSERT: what you stopped, observed, and restored]

Key lessons:
1. [INSERT: networking lesson]
2. [INSERT: automation/idempotence lesson]
3. [INSERT: troubleshooting/logging lesson]

Repository: [INSERT GITHUB URL]

#DevOps #Linux #Ansible #Vagrant #VirtualBox #Nginx #Systemd #InfrastructureAsCode #Automation #CloudEngineering
