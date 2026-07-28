#!/usr/bin/env bash
set -euo pipefail

if [[ ! -d /vagrant/ansible ]]; then
  echo "Run this script inside the control VM." >&2
  exit 1
fi

export ANSIBLE_NOCOLOR=1
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="/vagrant/evidence/${STAMP}"
mkdir -p "${OUT}"
cd /vagrant/ansible

run_capture() {
  local name="$1"
  shift
  {
    echo '$' "$@"
    "$@"
  } >"${OUT}/${name}.txt" 2>&1
}

run_capture 01-date date -u
run_capture 02-os bash -lc 'cat /etc/os-release; uname -a'
run_capture 03-ansible-version ansible --version
run_capture 04-inventory ansible-inventory --graph
run_capture 05-ansible-ping ansible lab -m ping
run_capture 06-network ansible lab -a 'ip -br address'
run_capture 07-users ansible lab -b -m ansible.builtin.shell -a 'id devops; id appsvc'
run_capture 08-permissions ansible lab -b -a "stat -c '%U %G %a %n' /opt/devops-lab /opt/devops-lab/bin"
run_capture 09-services ansible lab -b -a 'systemctl is-active lab-health-api'
run_capture 10-nginx ansible web -b -m ansible.builtin.shell -a 'nginx -t; systemctl is-active nginx'
run_capture 11-firewall ansible lab -b -a 'ufw status verbose'
run_capture 12-journal ansible lab -b -a 'journalctl -u lab-health-api -n 10 --no-pager'

{
  for ip in 192.168.56.11 192.168.56.12; do
    echo "### ${ip} landing page"
    curl --fail --silent --show-error "http://${ip}/" | grep -E 'Node:|Nginx is running'
    echo "### ${ip} health endpoint"
    curl --fail --silent --show-error "http://${ip}/healthz" | jq .
  done
} >"${OUT}/13-http.txt" 2>&1

sha256sum "${OUT}"/*.txt >"${OUT}/SHA256SUMS"
printf 'Evidence written to %s\n' "${OUT}"
