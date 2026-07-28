#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y ansible-core git openssh-client

install -m 600 -o devops -g devops /tmp/lab_ansible /home/devops/.ssh/id_ed25519
rm -f /tmp/lab_ansible

sudo -u devops ansible-galaxy collection install -r /vagrant/ansible/requirements.yml --force

cat >/usr/local/bin/lab-ansible <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
cd /vagrant/ansible
exec ansible "$@"
EOF
chmod 0755 /usr/local/bin/lab-ansible

cat >/usr/local/bin/lab-playbook <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
cd /vagrant/ansible
exec ansible-playbook "$@"
EOF
chmod 0755 /usr/local/bin/lab-playbook
