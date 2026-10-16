#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KEY_DIRECTORY="${PROJECT_ROOT}/.vagrant/keys"
PRIVATE_KEY="${KEY_DIRECTORY}/labadmin_ed25519"
PUBLIC_KEY="${PRIVATE_KEY}.pub"

umask 077
mkdir -p "${KEY_DIRECTORY}"

if [[ -f "${PRIVATE_KEY}" && -f "${PUBLIC_KEY}" ]]; then
  printf 'The lab administrator key pair already exists.\n'
elif [[ -e "${PRIVATE_KEY}" || -e "${PUBLIC_KEY}" ]]; then
  printf 'Refusing to replace an incomplete lab administrator key pair.\n' >&2
  exit 1
else
  ssh-keygen -q -t ed25519 -N '' -C 'labadmin@linux-lab' -f "${PRIVATE_KEY}"
  printf 'Created the lab administrator key pair under .vagrant/keys.\n'
fi

chmod 0600 "${PRIVATE_KEY}"
chmod 0644 "${PUBLIC_KEY}"
ssh-keygen -l -f "${PUBLIC_KEY}"
