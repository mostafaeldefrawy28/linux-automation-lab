#!/usr/bin/env bash
set -uo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VALIDATION_FAILURES=0

if [[ -d "${PROJECT_ROOT}/.venv/bin" ]]; then
  PATH="${PROJECT_ROOT}/.venv/bin:${PATH}"
fi

record_result() {
  local label="$1"
  local exit_code="$2"
  printf '%s: exit=%d\n' "${label}" "${exit_code}"
  if ((exit_code != 0)); then
    VALIDATION_FAILURES=$((VALIDATION_FAILURES + 1))
  fi
}

if python3 -c 'import yaml' >/dev/null 2>&1; then
  python3 - "${PROJECT_ROOT}" <<'PY'
import sys
from pathlib import Path

import yaml

root = Path(sys.argv[1])
ignored_parts = {".git", ".vagrant", ".venv"}
paths = [
    path
    for pattern in ("*.yml", "*.yaml")
    for path in sorted(root.rglob(pattern))
    if not ignored_parts.intersection(path.relative_to(root).parts)
]
for path in paths:
    with path.open(encoding="utf-8") as stream:
        yaml.safe_load(stream)
print(f"Parsed {len(paths)} YAML files.")
PY
  record_result "YAML validation" "$?"
else
  printf 'YAML validation: SKIP (PyYAML unavailable, exit=127)\n'
fi

bash_exit=0
while IFS= read -r -d '' script; do
  bash -n "${script}" || bash_exit=$?
done < <(find "${PROJECT_ROOT}/scripts" -type f -name '*.sh' -print0)
record_result "Shell syntax validation" "${bash_exit}"

if command -v ansible-playbook >/dev/null 2>&1; then
  (
    cd "${PROJECT_ROOT}" || exit 1
    ansible-playbook --syntax-check playbooks/site.yml
  )
  record_result "Ansible syntax validation" "$?"
else
  printf 'Ansible syntax validation: SKIP (ansible-playbook unavailable, exit=127)\n'
fi

if ((VALIDATION_FAILURES > 0)); then
  printf 'Validation failed with %d issue(s).\n' "${VALIDATION_FAILURES}" >&2
  exit 1
fi

printf 'All available static validations passed.\n'
