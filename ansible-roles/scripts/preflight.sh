#!/usr/bin/env bash
set -uo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WINDOWS_VAGRANT="/mnt/c/Program Files/Vagrant/bin/vagrant.exe"
WINDOWS_VBOXMANAGE="/mnt/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"
PREFLIGHT_FAILURES=0

pass() {
  printf 'PASS: %s\n' "$1"
}

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  PREFLIGHT_FAILURES=$((PREFLIGHT_FAILURES + 1))
}

is_executable() {
  [[ -x "$1" ]] || command -v "$1" >/dev/null 2>&1
}

if [[ -z "${VAGRANT_BIN:-}" ]]; then
  if [[ "$(uname -r)" == *microsoft* ]] && [[ -x "${WINDOWS_VAGRANT}" ]]; then
    VAGRANT_BIN="${WINDOWS_VAGRANT}"
  else
    VAGRANT_BIN="vagrant"
  fi
fi

if [[ -z "${VBOXMANAGE_BIN:-}" ]]; then
  if [[ "$(uname -r)" == *microsoft* ]] && [[ -x "${WINDOWS_VBOXMANAGE}" ]]; then
    VBOXMANAGE_BIN="${WINDOWS_VBOXMANAGE}"
  else
    VBOXMANAGE_BIN="VBoxManage"
  fi
fi

if is_executable "${VAGRANT_BIN}"; then
  vagrant_version="$("${VAGRANT_BIN}" --version 2>/dev/null | tr -d '\r')"
  pass "${vagrant_version} is available through ${VAGRANT_BIN}"
else
  fail "Vagrant is unavailable; set VAGRANT_BIN to a working executable"
fi

if is_executable "${VBOXMANAGE_BIN}"; then
  virtualbox_version="$("${VBOXMANAGE_BIN}" --version 2>/dev/null | tr -d '\r')"
  if "${VBOXMANAGE_BIN}" list vms >/dev/null 2>&1; then
    pass "VirtualBox ${virtualbox_version} is accessible through ${VBOXMANAGE_BIN}"
  else
    fail "VirtualBox is installed but its provider service is not accessible"
  fi
else
  fail "VirtualBox is unavailable; set VBOXMANAGE_BIN to a working executable"
fi

ANSIBLE_PLAYBOOK_BIN="${ANSIBLE_PLAYBOOK_BIN:-${PROJECT_ROOT}/.venv/bin/ansible-playbook}"
if is_executable "${ANSIBLE_PLAYBOOK_BIN}"; then
  ansible_version="$("${ANSIBLE_PLAYBOOK_BIN}" --version 2>/dev/null | head -n 1)"
  pass "${ansible_version} is available"
else
  fail "ansible-playbook is required; create the project virtual environment"
fi

if [[ -f "${PROJECT_ROOT}/.vagrant/machines/server/virtualbox/private_key" ]]; then
  key_mode="$(stat -c '%a' "${PROJECT_ROOT}/.vagrant/machines/server/virtualbox/private_key")"
  if [[ "${key_mode}" == "600" ]]; then
    pass "the generated Vagrant SSH key exists with mode 0600"
  else
    fail "set the generated Vagrant SSH key mode to 0600; found ${key_mode}"
  fi
else
  printf 'INFO: the generated SSH key will appear after the first vagrant up\n'
fi

if ((PREFLIGHT_FAILURES > 0)); then
  printf 'Preflight failed with %d issue(s).\n' "${PREFLIGHT_FAILURES}" >&2
  exit 1
fi

printf 'Preflight passed.\n'
