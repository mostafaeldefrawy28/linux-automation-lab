# 08 — GitHub Workflow

## Initialise the repository

```bash
git init
git branch -M main
git add .
git status
git commit -m "feat: build multi-VM Linux administration lab"
```

Before the first commit, verify that `.lab-keys/` is not staged:

```bash
git status --ignored
git ls-files | grep -E '(^|/)\.lab-keys/' && echo "STOP: key files are tracked"
```

The second command should return no tracked key files.

## Suggested commit history

```text
feat: define three-node Vagrant lab
feat: configure SSH users and permissions
feat: automate baseline configuration with Ansible
feat: deploy systemd health API and Nginx
feat: enforce UFW firewall policy
chore: add validation and evidence scripts
docs: add architecture and troubleshooting runbook
```

Do not fabricate this history after the work is complete. Use these commit boundaries while building or use one honest initial commit followed by real changes.

## Repository description

```text
Three-node Ubuntu Linux administration lab using Vagrant, Ansible, systemd, Nginx and UFW, with validation and troubleshooting documentation.
```

## Recommended topics

```text
ansible devops linux vagrant virtualbox nginx systemd ufw infrastructure-as-code homelab
```
