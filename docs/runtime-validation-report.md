# Runtime validation report

Validation was performed on 2026-10-16 and 2026-10-17 against the single
approved VM only.

## Environment

| Component | Measured version/state |
|---|---|
| Controller Python | 3.14.4 |
| ansible-core | 2.21.5 |
| ansible-lint | 26.10.1 |
| yamllint | 1.38.0 |
| Vagrant | 2.4.9 |
| VirtualBox | 7.2.14r174565 |
| Box | `bento/ubuntu-24.04` 202510.26.0 |
| VM | `server`, VirtualBox name `linux-infrastructure-lab`, running |
| Guest | Ubuntu 24.04.3 LTS, `linux-lab`, `192.168.56.20` |
| Resources | 1 vCPU, 1024 MiB RAM |

Every version/status command returned exit code 0.

## Playbook evidence

| Run | Exit | Recap |
|---|---:|---|
| Task 2 baseline first run | 0 | `ok=13 changed=1 unreachable=0 failed=0` |
| Task 2 baseline unchanged run | 0 | `ok=13 changed=0 unreachable=0 failed=0` |
| Task 3 successful access run | 0 | `ok=39 changed=3 unreachable=0 failed=0` |
| Task 3 unchanged run | 0 | `ok=37 changed=0 unreachable=0 failed=0` |
| Task 4 complete run | 0 | `ok=66 changed=0 unreachable=0 failed=0 skipped=1` |
| Task 5 second unchanged run | 0 | `ok=66 changed=0 unreachable=0 failed=0 skipped=1` |
| Drift recovery run | 0 | `ok=66 changed=1 unreachable=0 failed=0 skipped=1` |
| Final unchanged run | 0 | `ok=66 changed=0 unreachable=0 failed=0 skipped=1` |

The skipped task is the guarded `ufw --force enable` operation after UFW is
already active.

## Drift test

```bash
./.venv/bin/ansible server -b -m ansible.builtin.copy \
  -a 'dest=/var/www/linux-infrastructure-lab/index.html content=TASK5_DRIFT_TEST mode=0644 owner=root group=root'
curl --fail --silent --show-error http://192.168.56.20/
./.venv/bin/ansible-playbook playbooks/site.yml
./.venv/bin/ansible-playbook playbooks/site.yml
```

The injection command returned exit 0 and `changed=true`. HTTP returned 200
with the drift marker and without the expected marker. The recovery run changed
only the landing page (`changed=1`), HTTP then returned 200 with the expected
`linux-infrastructure-automation-ansible` marker and no drift marker. The
final run reported `changed=0`.

## Runtime assertions

`./scripts/runtime-validate.sh` returned exit 0 and verified:

- key-based SSH for both `vagrant` and `labadmin`;
- allowed NGINX-status sudo for `labadmin`, denied unrestricted `id`, and
  denied sudo for `labuser`;
- hostname, timezone, NTP synchronization, and active/enabled Chrony;
- `sshd -t`, effective SSH hardening, and `visudo -cf`;
- `nginx -t`, active/enabled NGINX, HTTP 200, and expected content;
- active/enabled UFW with exactly two inbound rules from the lab network.

Measured guest package versions:

| Package | Version |
|---|---|
| ca-certificates | 20240203 |
| chrony | 4.5-1ubuntu4.2 |
| curl | 8.5.0-2ubuntu10.6 |
| nginx | 1.24.0-2ubuntu7.18 |
| nginx-common | 1.24.0-2ubuntu7.18 |
| ufw | 0.36.2-6 |
| vim-tiny | 2:9.1.0016-1ubuntu7.9 |

APT history proves that this task installed `nginx` and its automatic
`nginx-common` dependency. UFW was already present in the box; the APT task
therefore returned `ok` and did not reinstall it.

## Commands and exit codes

```text
ansible linux_servers -m ansible.builtin.ping                 exit=0
ansible-playbook --syntax-check playbooks/site.yml            exit=0
ansible-lint                                                  exit=0
yamllint (project YAML, excluding .git/.venv/.vagrant)        exit=0
bash -n scripts/*.sh                                          exit=0
scripts/runtime-validate.sh                                   exit=0
curl --fail http://192.168.56.20/ + marker check              exit=0
Windows vagrant.exe status                                    exit=0
Windows VBoxManage.exe showvminfo                             exit=0
ansible-inventory --graph                                    exit=0
git diff --check                                             exit=0
git check-ignore .vagrant .venv and the private admin key    exit=0
```

The repository was initialized but intentionally not committed, so all source
files remain untracked. Consequently, `git diff --check` has no tracked patch
to inspect; yamllint, ansible-lint, YAML parsing, and shell syntax provide the
content checks. No commit, push, or index staging was performed.

## Failures found and corrected

- Task 4 attempt one stopped before UFW activation because sudo-filtered facts
  lacked `SSH_CONNECTION`: exit 2,
  `ok=50 changed=7 unreachable=0 failed=1`. NGINX was installed and healthy.
- Task 4 attempt two safely activated UFW and proved SSH/HTTP, then failed on
  an incorrect routed-policy text assertion: exit 2,
  `ok=66 changed=1 unreachable=0 failed=1`. Ubuntu reported routed traffic as
  `disabled`. The assertion was corrected and all later runs passed.
- The first helper-script execution returned exit 1 because its generated
  multi-line syntax contained stray characters. A second iteration found the
  effective `AllowUsers` values are emitted on separate lines. Both script
  issues were corrected; the recorded final execution returned exit 0.

None of these failures changed host networking or firewalls, removed the VM,
or lost either SSH path.

## Limitations

- The lab is one local VM and one Ubuntu release.
- The controller depends on Windows VirtualBox being reachable from WSL2.
- Windows `vagrant.exe ssh` is unreliable with WSL paths here; direct WSL SSH
  is verified.
- Console availability and a login prompt were verified visually. Automated
  console-login testing was intentionally avoided.
- Runtime logs are local ignored evidence rather than immutable CI artifacts.
