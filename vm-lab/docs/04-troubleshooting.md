# 04 — Troubleshooting Runbook

Use the sequence: **scope → connectivity → process → port → logs → configuration → dependency**.

## Vagrant cannot start a VM

```bash
vagrant status
vagrant up --provider=virtualbox --debug
VBoxManage list vms
```

Checks:

- Hardware virtualisation is enabled.
- Hypervisor conflicts are resolved.
- Enough RAM and disk space are available.
- The selected box supports your CPU architecture.

## Static IP is missing

Inside the VM:

```bash
ip -br address
ip route
networkctl status
sudo journalctl -u systemd-networkd -n 50 --no-pager
```

On the host, confirm that the `192.168.56.0/24` range does not conflict with VPN or corporate networks. Change the subnet consistently in the Vagrantfile, inventory, scripts, and documentation if needed.

## Ansible reports UNREACHABLE

From `control`:

```bash
ping -c 2 192.168.56.11
ssh -vvv -i ~/.ssh/id_ed25519 devops@192.168.56.11
ansible web1 -m ping -vvvv
```

Check:

- IP address and route.
- SSH service: `systemctl status ssh`.
- Port: `ss -lntp | grep :22`.
- Key permissions: private key `0600`; `.ssh` directory `0700`.
- UFW allows OpenSSH.

## Nginx does not start

```bash
sudo nginx -t
sudo systemctl status nginx --no-pager
sudo journalctl -u nginx -n 50 --no-pager
sudo ss -lntp | grep :80
```

Common causes: syntax error, duplicate listener, missing file, or another process using port 80.

## Health API is failing

```bash
sudo systemctl status lab-health-api --no-pager
sudo journalctl -u lab-health-api -n 50 --no-pager
curl -v http://127.0.0.1:9000/healthz
sudo ss -lntp | grep :9000
```

Check the systemd unit, Python script permissions, service user, and port conflicts.

## HTTP works inside VM but not from host

```bash
# Guest
sudo ufw status verbose
sudo ss -lntp | grep :80

# Host
curl -v http://127.0.0.1:8081
vagrant port web1
```

Verify the forwarded port and confirm it is bound to `127.0.0.1`.

## Ansible run is not idempotent

Run with diff and inspect changed tasks:

```bash
ansible-playbook playbooks/site.yml --diff
```

Look for commands without `changed_when`, templates containing dynamic values, or package metadata changing on every run.
