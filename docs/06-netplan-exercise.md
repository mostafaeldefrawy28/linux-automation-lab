# 06 — Manual Netplan Exercise

The primary lab uses Vagrant's `private_network` abstraction to assign static private addresses. Complete this exercise to demonstrate direct Ubuntu networking knowledge.

## 1. Discover the interface

```bash
ip -br link
ip -br address
ip route
ls -l /etc/netplan/
```

Do not assume the interface is named `eth1`; common names include `enp0s8`.

## 2. Back up the generated configuration

```bash
sudo cp -a /etc/netplan /etc/netplan.backup
```

## 3. Create a static configuration

Replace `enp0s8` with the correct private-network interface and use the node's planned address:

```yaml
network:
  version: 2
  ethernets:
    enp0s8:
      dhcp4: false
      addresses:
        - 192.168.56.11/24
```

Save it as `/etc/netplan/60-lab-static.yaml`.

## 4. Validate safely

```bash
sudo netplan generate
sudo netplan try
sudo netplan apply
ip -br address
ip route
```

Use `netplan try` from a local console where possible because a bad network change can terminate SSH access.

## 5. Restore

This VM is disposable. To return to the Vagrant-managed state:

```bash
vagrant destroy -f web1
vagrant up web1 --provider=virtualbox
```
