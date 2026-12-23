# LinkedIn Post Draft — review after runtime validation

I put together a reproducible Linux administration lab as a DevOps learning project, with infrastructure and configuration defined in code.

The lab defines three Ubuntu 24.04 virtual machines: an Ansible control node and two managed Nginx web nodes connected through a static private network. Vagrant and VirtualBox describe the VM environment, while Ansible roles configure the Linux hosts.

The repository includes:

- Multi-machine provisioning and static private IP addressing.
- SSH key-based access, Linux users and groups, and shared directory permissions.
- A custom Python health API managed by systemd.
- Nginx landing pages and reverse proxying to the health API.
- UFW rules and default firewall policies.
- Ansible inventory, roles, templates, handlers, verification scripts and troubleshooting guides.

The next step is to run the VMs, collect connectivity, HTTP, service and firewall evidence, compare two Ansible runs, and work through a service failure and recovery exercise. Runtime validation is still pending, so measured results are not available yet.

The lab is designed to practise how network addressing affects connectivity, how repeatable configuration can be checked through idempotence, and how HTTP responses and service logs help diagnose an upstream failure.

Repository: https://github.com/mostafaeldefrawy28/linux-vm-ansible-lab

#DevOps #Linux #Ansible #Vagrant #VirtualBox #Nginx #Systemd #InfrastructureAsCode #Automation
