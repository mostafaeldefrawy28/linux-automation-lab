#!/usr/bin/env bash
set -euo pipefail

NODE_NAME="${1:?node name is required}"
NODE_IP="${2:?node IP is required}"

export DEBIAN_FRONTEND=noninteractive

hostnamectl set-hostname "${NODE_NAME}"

cat >/etc/hosts <<'EOF'
127.0.0.1 localhost
127.0.1.1 __NODE_NAME__
192.168.56.10 control
192.168.56.11 web1
192.168.56.12 web2

# IPv6 defaults
::1 localhost ip6-localhost ip6-loopback
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
EOF
sed -i "s/__NODE_NAME__/${NODE_NAME}/g" /etc/hosts

apt-get update -y
apt-get install -y openssh-server python3 sudo curl ca-certificates
systemctl enable --now ssh

if ! id devops >/dev/null 2>&1; then
  useradd --create-home --shell /bin/bash devops
fi
usermod -aG sudo devops
install -d -m 700 -o devops -g devops /home/devops/.ssh
install -m 600 -o devops -g devops /tmp/lab_ansible.pub /home/devops/.ssh/authorized_keys

cat >/etc/sudoers.d/90-devops-lab <<'EOF'
devops ALL=(ALL) NOPASSWD:ALL
EOF
chmod 440 /etc/sudoers.d/90-devops-lab
visudo -cf /etc/sudoers.d/90-devops-lab

cat >/etc/motd <<EOF
Linux VM Ansible Lab
Node: ${NODE_NAME}
Private IP: ${NODE_IP}
Managed user: devops
EOF

rm -f /tmp/lab_ansible.pub
