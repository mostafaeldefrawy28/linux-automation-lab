#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAB_HOST="192.168.56.20"
KNOWN_HOSTS="${PROJECT_ROOT}/.vagrant/known_hosts"
VAGRANT_KEY="${PROJECT_ROOT}/.vagrant/machines/server/virtualbox/private_key"
ADMIN_KEY="${PROJECT_ROOT}/.vagrant/keys/labadmin_ed25519"

SSH_OPTIONS=(
  -o BatchMode=yes
  -o IdentitiesOnly=yes
  -o StrictHostKeyChecking=yes
  -o "UserKnownHostsFile=${KNOWN_HOSTS}"
)

for required_file in "${KNOWN_HOSTS}" "${VAGRANT_KEY}" "${ADMIN_KEY}"; do
  if [[ ! -f "${required_file}" ]]; then
    printf 'Missing runtime file: %s\n' "${required_file}" >&2
    exit 2
  fi
done

printf '%s\n' 'Checking key-based SSH identities...'
test "$(
  ssh -i "${VAGRANT_KEY}" "${SSH_OPTIONS[@]}" "vagrant@${LAB_HOST}" id -un
)" = "vagrant"
test "$(
  ssh -i "${ADMIN_KEY}" "${SSH_OPTIONS[@]}" "labadmin@${LAB_HOST}" id -un
)" = "labadmin"

printf '%s\n' 'Checking least-privilege sudo boundaries...'
ssh -i "${ADMIN_KEY}" "${SSH_OPTIONS[@]}" "labadmin@${LAB_HOST}" \
  sudo -n /usr/bin/systemctl status nginx >/dev/null
if ssh -i "${ADMIN_KEY}" "${SSH_OPTIONS[@]}" "labadmin@${LAB_HOST}" \
  sudo -n /usr/bin/id >/dev/null 2>&1; then
  printf '%s\n' 'labadmin unexpectedly received unrestricted sudo.' >&2
  exit 1
fi

printf '%s\n' 'Checking managed services, security, and packages...'
ssh -i "${VAGRANT_KEY}" "${SSH_OPTIONS[@]}" \
  "vagrant@${LAB_HOST}" /bin/bash -s <<'REMOTE'
set -eu

test "$(hostnamectl --static)" = "linux-lab"
test "$(timedatectl show --property=Timezone --value)" = "Etc/UTC"
test "$(timedatectl show --property=NTPSynchronized --value)" = "yes"

for service in chrony nginx ssh; do
  test "$(systemctl is-active "${service}")" = "active"
  test "$(systemctl is-enabled "${service}")" = "enabled"
done
test "$(systemctl is-enabled ufw)" = "enabled"

sudo /usr/sbin/nginx -t
sudo /usr/sbin/sshd -t
sudo /usr/sbin/visudo -cf /etc/sudoers.d/90-lab-admin

sshd_effective="$(sudo /usr/sbin/sshd -T)"
settings=(
  "permitrootlogin no"
  "pubkeyauthentication yes"
  "passwordauthentication no"
  "kbdinteractiveauthentication no"
  "x11forwarding no"
  "allowtcpforwarding no"
  "allowagentforwarding no"
  "allowusers vagrant"
  "allowusers labadmin"
)
for setting in "${settings[@]}"; do
  printf '%s\n' "${sshd_effective}" | grep -Fx "${setting}" >/dev/null
done

getent passwd labadmin >/dev/null
getent passwd labuser >/dev/null
if sudo -u labuser sudo -n /usr/bin/id >/dev/null 2>&1; then
  printf '%s\n' 'labuser unexpectedly received sudo access.' >&2
  exit 1
fi

ufw_status="$(sudo /usr/sbin/ufw status verbose)"
printf '%s\n' "${ufw_status}"
printf '%s\n' "${ufw_status}" | grep -F 'Status: active' >/dev/null
printf '%s\n' "${ufw_status}" |
  grep -E '^22/tcp +ALLOW IN +192\.168\.56\.0/24' >/dev/null
printf '%s\n' "${ufw_status}" |
  grep -E '^80/tcp +ALLOW IN +192\.168\.56\.0/24' >/dev/null
test "$(
  printf '%s\n' "${ufw_status}" | grep -c 'ALLOW IN'
)" -eq 2

dpkg-query -W -f='${Package}=${Version}\n' \
  ca-certificates chrony curl nginx nginx-common ufw vim-tiny
REMOTE

printf '%s\n' 'Checking managed HTTP response...'
http_body="$(curl --fail --silent --show-error "http://${LAB_HOST}/")"
printf '%s\n' "${http_body}" |
  grep -F 'linux-infrastructure-automation-ansible' >/dev/null

printf '%s\n' 'All runtime validations passed.'
