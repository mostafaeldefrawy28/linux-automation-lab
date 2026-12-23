#!/usr/bin/env bash
set -euo pipefail

cd /vagrant/ansible

echo "== 1. Ansible connectivity =="
ansible lab -m ping

echo "== 2. Hostnames and network addresses =="
ansible lab -a "hostnamectl --static"
ansible lab -a "ip -br address"

echo "== 3. Service state =="
ansible web -a "systemctl is-active nginx"
ansible lab -a "systemctl is-active lab-health-api"

echo "== 4. Firewall state =="
ansible lab -b -a "ufw status verbose"

echo "== 5. HTTP checks =="
for ip in 192.168.56.11 192.168.56.12; do
  echo "-- ${ip} landing page"
  curl --fail --silent --show-error "http://${ip}/" | grep -E "Node:|Nginx is running"
  echo "-- ${ip} health API"
  curl --fail --silent --show-error "http://${ip}/healthz" | jq .
done

echo "== 6. Recent application logs =="
ansible lab -b -a "journalctl -u lab-health-api --no-pager -n 5"

echo "LAB VERIFICATION PASSED"
