#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KEY_DIR="${ROOT_DIR}/.lab-keys"
KEY_FILE="${KEY_DIR}/ansible"

if ! command -v ssh-keygen >/dev/null 2>&1; then
  echo "ERROR: ssh-keygen is required. Install/enable the OpenSSH client first." >&2
  exit 1
fi

mkdir -p "${KEY_DIR}"
chmod 700 "${KEY_DIR}"

if [[ -f "${KEY_FILE}" || -f "${KEY_FILE}.pub" ]]; then
  echo "Lab key already exists: ${KEY_FILE}"
  exit 0
fi

ssh-keygen -t ed25519 -a 64 -N "" -C "linux-vm-ansible-lab" -f "${KEY_FILE}"
chmod 600 "${KEY_FILE}"
chmod 644 "${KEY_FILE}.pub"
echo "Created lab-only SSH key at ${KEY_FILE}"
