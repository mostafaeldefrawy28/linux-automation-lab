# 03 — Validation and Evidence

Run these checks and save the outputs in your project notes.

## VM and network

```bash
vagrant status
vagrant ssh control -c "ip -br address; ip route"
vagrant ssh web1 -c "ip -br address; ip route"
vagrant ssh web2 -c "ip -br address; ip route"
```

## SSH and Ansible

```bash
vagrant ssh control
cd /vagrant/ansible
ansible-inventory --graph
ansible lab -m ping
```

## Users and permissions

```bash
ansible lab -b -a "id devops"
ansible lab -b -a "id appsvc"
ansible lab -b -a "stat -c '%U %G %a %n' /opt/devops-lab /opt/devops-lab/bin"
```

Expected directory mode: `2775`, which preserves the shared group on newly created files.

## systemd and logs

```bash
ansible lab -b -a "systemctl is-enabled lab-health-api"
ansible lab -b -a "systemctl is-active lab-health-api"
ansible lab -b -a "journalctl -u lab-health-api -n 10 --no-pager"
```

## Nginx and firewall

```bash
ansible web -b -a "nginx -t"
ansible web -b -a "systemctl is-active nginx"
ansible lab -b -a "ufw status verbose"
```

## HTTP

```bash
curl -i http://192.168.56.11/
curl -i http://192.168.56.12/
curl -s http://192.168.56.11/healthz | jq .
curl -s http://192.168.56.12/healthz | jq .
```

## Failure test

Stop the health API on web1 and observe Nginx returning an upstream error:

```bash
ansible web1 -b -a "systemctl stop lab-health-api"
curl -i http://192.168.56.11/healthz
ansible web1 -b -a "systemctl start lab-health-api"
curl -i http://192.168.56.11/healthz
```

Then inspect the logs:

```bash
ansible web1 -b -a "journalctl -u lab-health-api --since '-5 minutes' --no-pager"
ansible web1 -b -a "tail -n 20 /var/log/nginx/devops-lab.error.log"
```
